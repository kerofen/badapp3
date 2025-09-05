import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'dart:typed_data';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../l10n/strings.dart';
import '../../data/db.dart';
import '../../match/models/match_models.dart';

class MatchDetailScreen extends ConsumerStatefulWidget {
  final int matchId;

  const MatchDetailScreen({super.key, required this.matchId});

  @override
  ConsumerState<MatchDetailScreen> createState() => _MatchDetailScreenState();
}

class _MatchDetailScreenState extends ConsumerState<MatchDetailScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  Map<String, dynamic>? _matchDetails;

  @override
  void initState() {
    super.initState();
    _loadMatchDetails();
  }

  Future<void> _loadMatchDetails() async {
    final db = ref.read(databaseProvider);
    final details = await db.matchesDao.getMatchDetails(widget.matchId);
    if (mounted) {
      setState(() {
        _matchDetails = details;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    
    if (_matchDetails == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(s.matchDetails),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final match = _matchDetails!['match'] as Match;
    final rules = MatchRules.fromJsonString(match.rules);
    final sideA = _matchDetails!['sideA'];
    final sideB = _matchDetails!['sideB'];
    final playerA1 = sideA['player1'] as Player?;
    final playerA2 = sideA['player2'] as Player?;
    final playerB1 = sideB['player1'] as Player?;
    final playerB2 = sideB['player2'] as Player?;
    final setScores = _matchDetails!['setScores'] as List<SetScore>;
    final stats = _matchDetails!['stats'] as Stat?;

    final teamAName = match.type == 'double' && playerA2 != null
        ? '${playerA1?.name ?? 'Team A'} / ${playerA2.name}'
        : playerA1?.name ?? 'Team A';
    final teamBName = match.type == 'double' && playerB2 != null
        ? '${playerB1?.name ?? 'Team B'} / ${playerB2.name}'
        : playerB1?.name ?? 'Team B';

    return Scaffold(
      appBar: AppBar(
        title: Text(s.matchDetails),
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              PopupMenuItem(
                child: Row(
                  children: [
                    const Icon(Icons.image),
                    const SizedBox(width: 8),
                    Text(s.shareImage),
                  ],
                ),
                onTap: () => _shareAsImage(),
              ),
              PopupMenuItem(
                child: Row(
                  children: [
                    const Icon(Icons.text_fields),
                    const SizedBox(width: 8),
                    Text(s.shareText),
                  ],
                ),
                onTap: () => _shareAsText(),
              ),
              PopupMenuItem(
                child: Row(
                  children: [
                    const Icon(Icons.delete, color: Colors.red),
                    const SizedBox(width: 8),
                    Text(s.deleteMatch, style: const TextStyle(color: Colors.red)),
                  ],
                ),
                onTap: () => _confirmDelete(),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Screenshot(
          controller: _screenshotController,
          child: Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              match.type == 'single'
                                  ? Icons.person
                                  : Icons.people,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              match.type == 'single' ? s.singles : s.doubles,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const Spacer(),
                            Text(
                              DateFormat('yyyy/MM/dd HH:mm')
                                  .format(match.createdAt),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const Divider(),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (match.winner == 'A')
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.emoji_events,
                                          size: 20,
                                          color: Colors.amber,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          s.winner,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  Text(
                                    teamAName,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: match.winner == 'A'
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${setScores.where((s) => s.winner == 'A').length}',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: match.winner == 'A'
                                    ? Theme.of(context).colorScheme.primary
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (match.winner == 'B')
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.emoji_events,
                                          size: 20,
                                          color: Colors.amber,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          s.winner,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  Text(
                                    teamBName,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: match.winner == 'B'
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${setScores.where((s) => s.winner == 'B').length}',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: match.winner == 'B'
                                    ? Theme.of(context).colorScheme.primary
                                    : null,
                              ),
                            ),
                          ],
                        ),
                        if (match.durationSec != null) ...[
                          const Divider(),
                          Row(
                            children: [
                              Icon(
                                Icons.timer,
                                size: 16,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${s.duration}: ${_formatDuration(match.durationSec!)}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  s.setScore,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ...setScores.map((setScore) => Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text('${setScore.setIndex + 1}'),
                        ),
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            Text(
                              '${setScore.aPoints}',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: setScore.winner == 'A'
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                            const Text('-', style: TextStyle(fontSize: 20)),
                            Text(
                              '${setScore.bPoints}',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: setScore.winner == 'B'
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                        trailing: setScore.durationSec != null
                            ? Text(_formatDuration(setScore.durationSec!))
                            : null,
                      ),
                    )),
                if (stats != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    s.statistics,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _buildStatRow(s.matchPoints, stats.aMatchPoints,
                              stats.bMatchPoints),
                          const Divider(),
                          _buildStatRow(s.longestStreak, stats.aLongestStreak,
                              stats.bLongestStreak),
                          const Divider(),
                          _buildStatRow(s.servePoints, stats.aServePoints,
                              stats.bServePoints),
                          const Divider(),
                          _buildStatRow(s.totalPoints, stats.aTotalPoints,
                              stats.bTotalPoints),
                        ],
                      ),
                    ),
                  ),
                ],
                if (match.tournament != null ||
                    match.referee != null ||
                    match.serviceJudge != null) ...[
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (match.tournament != null)
                            _buildInfoRow(
                                Icons.emoji_events, s.tournamentName,
                                match.tournament!),
                          if (match.referee != null)
                            _buildInfoRow(
                                Icons.person, s.refereeName, match.referee!),
                          if (match.serviceJudge != null)
                            _buildInfoRow(Icons.person_outline, s.serviceJudge,
                                match.serviceJudge!),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, int valueA, int valueB) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Text(
              valueA.toString(),
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(
            width: 60,
            child: Text(
              valueB.toString(),
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }

  String _formatDuration(int seconds) {
    final duration = Duration(seconds: seconds);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final secs = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours}h ${minutes}m ${secs}s';
    }
    return '${minutes}m ${secs}s';
  }

  Future<void> _shareAsImage() async {
    try {
      final image = await _screenshotController.capture();
      if (image != null) {
        final directory = await getTemporaryDirectory();
        final imagePath = '${directory.path}/match_${widget.matchId}.png';
        final file = File(imagePath);
        await file.writeAsBytes(image);
        await Share.shareXFiles([XFile(imagePath)]);
      }
    } catch (e) {
      print('Error sharing image: $e');
    }
  }

  Future<void> _shareAsText() async {
    final match = _matchDetails!['match'] as Match;
    final sideA = _matchDetails!['sideA'];
    final sideB = _matchDetails!['sideB'];
    final playerA1 = sideA['player1'] as Player?;
    final playerA2 = sideA['player2'] as Player?;
    final playerB1 = sideB['player1'] as Player?;
    final playerB2 = sideB['player2'] as Player?;
    final setScores = _matchDetails!['setScores'] as List<SetScore>;

    final teamAName = match.type == 'double' && playerA2 != null
        ? '${playerA1?.name ?? 'Team A'} / ${playerA2.name}'
        : playerA1?.name ?? 'Team A';
    final teamBName = match.type == 'double' && playerB2 != null
        ? '${playerB1?.name ?? 'Team B'} / ${playerB2.name}'
        : playerB1?.name ?? 'Team B';

    final setsWonA = setScores.where((s) => s.winner == 'A').length;
    final setsWonB = setScores.where((s) => s.winner == 'B').length;

    String text = '🏸 Badminton Match Result\n\n';
    text += '$teamAName vs $teamBName\n';
    text += 'Sets: $setsWonA - $setsWonB\n\n';

    for (final setScore in setScores) {
      text +=
          'Set ${setScore.setIndex + 1}: ${setScore.aPoints} - ${setScore.bPoints}\n';
    }

    if (match.winner != null) {
      final winner = match.winner == 'A' ? teamAName : teamBName;
      text += '\n🏆 Winner: $winner\n';
    }

    text += '\n📱 Scored with Badminton Scorer App';

    await Share.share(text);
  }

  Future<void> _confirmDelete() async {
    final s = ref.read(stringsProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.deleteMatch),
        content: Text(s.deleteMatchConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text(s.deleteMatch),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final db = ref.read(databaseProvider);
      await db.matchesDao.deleteMatch(widget.matchId);
      Navigator.pop(context);
    }
  }
}