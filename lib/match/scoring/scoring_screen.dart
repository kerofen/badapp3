import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../l10n/strings.dart';
import '../../services/preferences.dart';
import '../../services/tts_service.dart';
import '../../services/asr_service.dart';
import '../../data/db.dart';
import '../models/match_models.dart';
import '../models/commands.dart';
import 'widgets/court_view.dart';
import 'widgets/large_score_buttons.dart';
import 'widgets/action_bar.dart';
import 'widgets/interval_card.dart';

final matchStateProvider = StateNotifierProvider.autoDispose<MatchStateNotifier, MatchState?>((ref) {
  return MatchStateNotifier(ref);
});

class MatchStateNotifier extends StateNotifier<MatchState?> {
  final Ref ref;
  Timer? _timer;
  StreamSubscription? _commandSubscription;
  List<MatchState> _history = [];

  MatchStateNotifier(this.ref) : super(null);

  Future<void> initializeMatch(Map<String, dynamic> matchData) async {
    final db = ref.read(databaseProvider);
    final type = matchData['type'] as MatchType;
    final rules = matchData['rules'] as MatchRules;
    final teamA = matchData['teamA'] as TeamInfo;
    final teamB = matchData['teamB'] as TeamInfo;
    
    final matchId = await db.matchesDao.createMatch(MatchesCompanion.insert(
      type: type == MatchType.single ? 'single' : 'double',
      rules: rules.toJsonString(),
      tournament: Value(matchData['tournament'] as String?),
      referee: Value(matchData['referee'] as String?),
      serviceJudge: Value(matchData['serviceJudge'] as String?),
    ));

    await db.matchesDao.insertMatchSide(MatchSidesCompanion.insert(
      matchId: matchId,
      side: 'A',
      player1Id: Value(teamA.player1.id),
      player2Id: Value(teamA.player2?.id),
      countryCode: Value(teamA.countryCode ?? teamA.player1.countryCode),
    ));

    await db.matchesDao.insertMatchSide(MatchSidesCompanion.insert(
      matchId: matchId,
      side: 'B',
      player1Id: Value(teamB.player1.id),
      player2Id: Value(teamB.player2?.id),
      countryCode: Value(teamB.countryCode ?? teamB.player1.countryCode),
    ));

    await db.matchesDao.insertSetScore(SetScoresCompanion.insert(
      matchId: matchId,
      setIndex: 0,
    ));

    state = MatchState(
      matchId: matchId,
      type: type,
      rules: rules,
      startTime: DateTime.now(),
    );

    _startTimer();
    _setupVoiceCommands();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state != null && !state!.isCompleted) {
        state = state!.copyWith(
          elapsedTime: DateTime.now().difference(state!.startTime),
        );
      }
    });
  }

  void _setupVoiceCommands() {
    final asrService = ref.read(asrServiceProvider);
    if (asrService.isEnabled) {
      _commandSubscription = asrService.commandStream.listen((command) {
        _handleVoiceCommand(command);
      });
      asrService.startListening();
    }
  }

  void _handleVoiceCommand(VoiceCommand command) {
    switch (command.type) {
      case CommandType.pointA:
        addPoint(Side.A);
        break;
      case CommandType.pointB:
        addPoint(Side.B);
        break;
      case CommandType.undo:
        undo();
        break;
      case CommandType.redo:
        redo();
        break;
      case CommandType.rotation:
        // TODO: Implement rotation
        break;
      case CommandType.serveChange:
        // TODO: Implement serve change
        break;
      default:
        break;
    }
  }

  Future<void> addPoint(Side side) async {
    if (state == null || state!.isCompleted) return;

    _saveHistory();

    final db = ref.read(databaseProvider);
    final tts = ref.read(ttsServiceProvider);
    final language = ref.read(languageProvider);
    
    final newState = state!.copyWith(
      scoreA: side == Side.A ? state!.scoreA + 1 : state!.scoreA,
      scoreB: side == Side.B ? state!.scoreB + 1 : state!.scoreB,
      totalPointsA: side == Side.A ? state!.totalPointsA + 1 : state!.totalPointsA,
      totalPointsB: side == Side.B ? state!.totalPointsB + 1 : state!.totalPointsB,
    );

    if (side == Side.A) {
      newState = newState.copyWith(
        consecutivePointsA: state!.consecutivePointsA + 1,
        consecutivePointsB: 0,
        longestStreakA: (state!.consecutivePointsA + 1) > state!.longestStreakA
            ? state!.consecutivePointsA + 1
            : state!.longestStreakA,
      );
      if (state!.currentServer == Side.A) {
        newState = newState.copyWith(servePointsA: state!.servePointsA + 1);
      }
    } else {
      newState = newState.copyWith(
        consecutivePointsB: state!.consecutivePointsB + 1,
        consecutivePointsA: 0,
        longestStreakB: (state!.consecutivePointsB + 1) > state!.longestStreakB
            ? state!.consecutivePointsB + 1
            : state!.longestStreakB,
      );
      if (state!.currentServer == Side.B) {
        newState = newState.copyWith(servePointsB: state!.servePointsB + 1);
      }
    }

    final setWon = _checkSetWin(newState);
    if (setWon != null) {
      final currentSet = await db.matchesDao.getCurrentSet(state!.matchId);
      if (currentSet != null) {
        await db.matchesDao.updateSetScore(currentSet.copyWith(
          aPoints: newState.scoreA,
          bPoints: newState.scoreB,
          isCompleted: true,
          winner: Value(setWon.name),
        ));
      }

      final completedSet = SetResult(
        setNumber: state!.currentSet,
        scoreA: newState.scoreA,
        scoreB: newState.scoreB,
        winner: setWon,
        duration: DateTime.now().difference(state!.startTime),
      );

      newState = newState.copyWith(
        completedSets: [...state!.completedSets, completedSet],
        setsWonA: setWon == Side.A ? state!.setsWonA + 1 : state!.setsWonA,
        setsWonB: setWon == Side.B ? state!.setsWonB + 1 : state!.setsWonB,
        scoreA: 0,
        scoreB: 0,
        currentSet: state!.currentSet + 1,
      );

      tts.announceGameEnd(newState.setsWonA, newState.setsWonB, language);

      final matchWon = _checkMatchWin(newState);
      if (matchWon != null) {
        newState = newState.copyWith(
          isCompleted: true,
          winner: matchWon,
        );

        await db.matchesDao.updateMatch((await db.matchesDao.getMatchById(state!.matchId))!.copyWith(
          isCompleted: true,
          winner: Value(matchWon.name),
          durationSec: Value(newState.elapsedTime.inSeconds),
        ));

        await db.matchesDao.insertOrUpdateStats(
          state!.matchId,
          StatsCompanion.insert(
            matchId: state!.matchId,
            aMatchPoints: Value(newState.matchPointsA),
            aLongestStreak: Value(newState.longestStreakA),
            aServePoints: Value(newState.servePointsA),
            aTotalPoints: Value(newState.totalPointsA),
            bMatchPoints: Value(newState.matchPointsB),
            bLongestStreak: Value(newState.longestStreakB),
            bServePoints: Value(newState.servePointsB),
            bTotalPoints: Value(newState.totalPointsB),
          ),
        );

        final teamName = matchWon == Side.A ? 'Side A' : 'Side B';
        tts.announceMatchEnd(teamName, language);
      } else {
        await db.matchesDao.insertSetScore(SetScoresCompanion.insert(
          matchId: state!.matchId,
          setIndex: newState.currentSet,
        ));
      }
    } else {
      final currentSet = await db.matchesDao.getCurrentSet(state!.matchId);
      if (currentSet != null) {
        await db.matchesDao.updateSetScore(currentSet.copyWith(
          aPoints: newState.scoreA,
          bPoints: newState.scoreB,
        ));
      }

      tts.announceScore(newState.scoreA, newState.scoreB, language);
    }

    if (newState.shouldSwitchServer) {
      newState = newState.copyWith(
        currentServer: state!.currentServer == Side.A ? Side.B : Side.A,
      );
    }

    state = newState;

    if (state!.shouldInterval) {
      state = state!.copyWith(isIntervalActive: true);
      tts.announceInterval(language);
    }
  }

  Side? _checkSetWin(MatchState state) {
    final target = state.rules.pointsPerGame;
    
    if (state.rules.deuce) {
      if (state.scoreA >= target && state.scoreA - state.scoreB >= 2) {
        return Side.A;
      }
      if (state.scoreB >= target && state.scoreB - state.scoreA >= 2) {
        return Side.B;
      }
      if (state.scoreA >= 30 || state.scoreB >= 30) {
        return state.scoreA > state.scoreB ? Side.A : Side.B;
      }
    } else {
      if (state.scoreA >= target) return Side.A;
      if (state.scoreB >= target) return Side.B;
    }
    
    return null;
  }

  Side? _checkMatchWin(MatchState state) {
    final targetSets = (state.rules.maxGames / 2).ceil();
    
    if (state.setsWonA >= targetSets) return Side.A;
    if (state.setsWonB >= targetSets) return Side.B;
    
    return null;
  }

  void _saveHistory() {
    if (state != null) {
      _history.add(state!);
      if (_history.length > 100) {
        _history.removeAt(0);
      }
    }
  }

  void undo() {
    if (_history.isNotEmpty) {
      state = _history.removeLast();
    }
  }

  void redo() {
    // TODO: Implement redo functionality
  }

  void resumeFromInterval() {
    if (state != null) {
      state = state!.copyWith(isIntervalActive: false);
      final tts = ref.read(ttsServiceProvider);
      final language = ref.read(languageProvider);
      tts.announceResumePlay(language);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _commandSubscription?.cancel();
    final asrService = ref.read(asrServiceProvider);
    asrService.stopListening();
    super.dispose();
  }
}

class ScoringScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> matchData;

  const ScoringScreen({super.key, required this.matchData});

  @override
  ConsumerState<ScoringScreen> createState() => _ScoringScreenState();
}

class _ScoringScreenState extends ConsumerState<ScoringScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(matchStateProvider.notifier).initializeMatch(widget.matchData);
      
      final keepScreenOn = ref.read(keepScreenOnProvider);
      if (keepScreenOn) {
        WakelockPlus.enable();
      }
    });
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final matchState = ref.watch(matchStateProvider);
    
    if (matchState == null) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${s.score}: ${matchState.scoreA} - ${matchState.scoreB}'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: Text(
                _formatTime(matchState.elapsedTime),
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              _buildSetScore(matchState),
              Expanded(
                child: CourtView(
                  matchState: matchState,
                  teamA: widget.matchData['teamA'] as TeamInfo,
                  teamB: widget.matchData['teamB'] as TeamInfo,
                ),
              ),
              LargeScoreButtons(
                matchState: matchState,
                onScoreA: () => ref.read(matchStateProvider.notifier).addPoint(Side.A),
                onScoreB: () => ref.read(matchStateProvider.notifier).addPoint(Side.B),
              ),
              ActionBar(
                matchState: matchState,
                onUndo: () => ref.read(matchStateProvider.notifier).undo(),
                onRedo: () => ref.read(matchStateProvider.notifier).redo(),
              ),
            ],
          ),
          if (matchState.isIntervalActive)
            IntervalCard(
              onResume: () => ref.read(matchStateProvider.notifier).resumeFromInterval(),
            ),
          if (matchState.isCompleted)
            _buildMatchEndDialog(context, matchState),
        ],
      ),
    );
  }

  Widget _buildSetScore(MatchState state) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceVariant,
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(
            'Sets: ${state.setsWonA}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Text(
            '-',
            style: const TextStyle(fontSize: 18),
          ),
          Text(
            '${state.setsWonB}',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchEndDialog(BuildContext context, MatchState state) {
    final s = ref.watch(stringsProvider);
    
    return Container(
      color: Colors.black54,
      child: Center(
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.emoji_events,
                  size: 64,
                  color: Colors.amber,
                ),
                const SizedBox(height: 16),
                Text(
                  '${s.winner}: ${state.winner == Side.A ? "Side A" : "Side B"}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  '${s.setScore}: ${state.setsWonA} - ${state.setsWonB}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  '${s.matchTime}: ${_formatTime(state.elapsedTime)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => context.go('/'),
                  child: Text(s.ok),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}