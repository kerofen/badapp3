import 'package:flutter/foundation.dart';
import 'dart:convert';

@immutable
class MatchRules {
  final int maxGames;
  final int pointsPerGame;
  final bool deuce;
  final bool useSeed;
  final bool useCountry;

  const MatchRules({
    this.maxGames = 3,
    this.pointsPerGame = 21,
    this.deuce = true,
    this.useSeed = false,
    this.useCountry = false,
  });

  Map<String, dynamic> toJson() => {
    'maxGames': maxGames,
    'pointsPerGame': pointsPerGame,
    'deuce': deuce,
    'useSeed': useSeed,
    'useCountry': useCountry,
  };

  factory MatchRules.fromJson(Map<String, dynamic> json) => MatchRules(
    maxGames: json['maxGames'] ?? 3,
    pointsPerGame: json['pointsPerGame'] ?? 21,
    deuce: json['deuce'] ?? true,
    useSeed: json['useSeed'] ?? false,
    useCountry: json['useCountry'] ?? false,
  );

  String toJsonString() => jsonEncode(toJson());

  factory MatchRules.fromJsonString(String jsonString) {
    try {
      return MatchRules.fromJson(jsonDecode(jsonString));
    } catch (e) {
      return const MatchRules();
    }
  }

  MatchRules copyWith({
    int? maxGames,
    int? pointsPerGame,
    bool? deuce,
    bool? useSeed,
    bool? useCountry,
  }) {
    return MatchRules(
      maxGames: maxGames ?? this.maxGames,
      pointsPerGame: pointsPerGame ?? this.pointsPerGame,
      deuce: deuce ?? this.deuce,
      useSeed: useSeed ?? this.useSeed,
      useCountry: useCountry ?? this.useCountry,
    );
  }
}

enum MatchType { single, double }

enum Side { A, B }

enum Server { A1, A2, B1, B2 }

class MatchState {
  final int matchId;
  final MatchType type;
  final MatchRules rules;
  final int currentSet;
  final int scoreA;
  final int scoreB;
  final List<SetResult> completedSets;
  final Side currentServer;
  final Server? currentServerPosition;
  final int setsWonA;
  final int setsWonB;
  final bool isIntervalActive;
  final DateTime startTime;
  final Duration elapsedTime;
  final bool isCompleted;
  final Side? winner;
  final int consecutivePointsA;
  final int consecutivePointsB;
  final int longestStreakA;
  final int longestStreakB;
  final int servePointsA;
  final int servePointsB;
  final int totalPointsA;
  final int totalPointsB;
  final int matchPointsA;
  final int matchPointsB;

  MatchState({
    required this.matchId,
    required this.type,
    required this.rules,
    this.currentSet = 0,
    this.scoreA = 0,
    this.scoreB = 0,
    this.completedSets = const [],
    this.currentServer = Side.A,
    this.currentServerPosition,
    this.setsWonA = 0,
    this.setsWonB = 0,
    this.isIntervalActive = false,
    required this.startTime,
    this.elapsedTime = Duration.zero,
    this.isCompleted = false,
    this.winner,
    this.consecutivePointsA = 0,
    this.consecutivePointsB = 0,
    this.longestStreakA = 0,
    this.longestStreakB = 0,
    this.servePointsA = 0,
    this.servePointsB = 0,
    this.totalPointsA = 0,
    this.totalPointsB = 0,
    this.matchPointsA = 0,
    this.matchPointsB = 0,
  });

  bool get shouldInterval {
    if (isIntervalActive) return false;
    if ((scoreA == 11 || scoreB == 11) && currentSet < rules.maxGames) {
      return scoreA + scoreB == 11 || scoreA + scoreB == 12;
    }
    return false;
  }

  bool get isSetPoint {
    if (rules.deuce) {
      if (scoreA >= rules.pointsPerGame - 1 || scoreB >= rules.pointsPerGame - 1) {
        if (scoreA >= rules.pointsPerGame && scoreA - scoreB >= 2) return true;
        if (scoreB >= rules.pointsPerGame && scoreB - scoreA >= 2) return true;
        if (scoreA >= rules.pointsPerGame - 1 && scoreB < rules.pointsPerGame - 1) return true;
        if (scoreB >= rules.pointsPerGame - 1 && scoreA < rules.pointsPerGame - 1) return true;
      }
    } else {
      return scoreA >= rules.pointsPerGame - 1 || scoreB >= rules.pointsPerGame - 1;
    }
    return false;
  }

  bool get isMatchPoint {
    final targetSets = (rules.maxGames / 2).ceil();
    if (setsWonA >= targetSets - 1 && isSetPoint && scoreA > scoreB) return true;
    if (setsWonB >= targetSets - 1 && isSetPoint && scoreB > scoreA) return true;
    return false;
  }

  Side get servingSide => currentServer;

  bool get shouldSwitchServer {
    final totalPoints = scoreA + scoreB;
    if (type == MatchType.single) {
      return totalPoints > 0 && totalPoints % 2 == 0;
    } else {
      return totalPoints > 0 && totalPoints % 2 == 0;
    }
  }

  bool get shouldSwitchCourt {
    final targetSets = (rules.maxGames / 2).ceil();
    if (currentSet >= targetSets * 2 - 1) {
      return (scoreA == rules.pointsPerGame ~/ 2) || (scoreB == rules.pointsPerGame ~/ 2);
    }
    return false;
  }

  MatchState copyWith({
    int? currentSet,
    int? scoreA,
    int? scoreB,
    List<SetResult>? completedSets,
    Side? currentServer,
    Server? currentServerPosition,
    int? setsWonA,
    int? setsWonB,
    bool? isIntervalActive,
    Duration? elapsedTime,
    bool? isCompleted,
    Side? winner,
    int? consecutivePointsA,
    int? consecutivePointsB,
    int? longestStreakA,
    int? longestStreakB,
    int? servePointsA,
    int? servePointsB,
    int? totalPointsA,
    int? totalPointsB,
    int? matchPointsA,
    int? matchPointsB,
  }) {
    return MatchState(
      matchId: matchId,
      type: type,
      rules: rules,
      currentSet: currentSet ?? this.currentSet,
      scoreA: scoreA ?? this.scoreA,
      scoreB: scoreB ?? this.scoreB,
      completedSets: completedSets ?? this.completedSets,
      currentServer: currentServer ?? this.currentServer,
      currentServerPosition: currentServerPosition ?? this.currentServerPosition,
      setsWonA: setsWonA ?? this.setsWonA,
      setsWonB: setsWonB ?? this.setsWonB,
      isIntervalActive: isIntervalActive ?? this.isIntervalActive,
      startTime: startTime,
      elapsedTime: elapsedTime ?? this.elapsedTime,
      isCompleted: isCompleted ?? this.isCompleted,
      winner: winner ?? this.winner,
      consecutivePointsA: consecutivePointsA ?? this.consecutivePointsA,
      consecutivePointsB: consecutivePointsB ?? this.consecutivePointsB,
      longestStreakA: longestStreakA ?? this.longestStreakA,
      longestStreakB: longestStreakB ?? this.longestStreakB,
      servePointsA: servePointsA ?? this.servePointsA,
      servePointsB: servePointsB ?? this.servePointsB,
      totalPointsA: totalPointsA ?? this.totalPointsA,
      totalPointsB: totalPointsB ?? this.totalPointsB,
      matchPointsA: matchPointsA ?? this.matchPointsA,
      matchPointsB: matchPointsB ?? this.matchPointsB,
    );
  }
}

class SetResult {
  final int setNumber;
  final int scoreA;
  final int scoreB;
  final Side winner;
  final Duration duration;

  SetResult({
    required this.setNumber,
    required this.scoreA,
    required this.scoreB,
    required this.winner,
    required this.duration,
  });
}

class PlayerInfo {
  final int? id;
  final String name;
  final String? countryCode;
  final int? seed;

  PlayerInfo({
    this.id,
    required this.name,
    this.countryCode,
    this.seed,
  });
}

class TeamInfo {
  final PlayerInfo player1;
  final PlayerInfo? player2;
  final String? teamName;
  final String? countryCode;

  TeamInfo({
    required this.player1,
    this.player2,
    this.teamName,
    this.countryCode,
  });

  String get displayName {
    if (teamName != null) return teamName!;
    if (player2 != null) {
      return '${player1.name} / ${player2!.name}';
    }
    return player1.name;
  }
}

class MatchInfo {
  final MatchType type;
  final MatchRules rules;
  final TeamInfo teamA;
  final TeamInfo teamB;
  final String? tournament;
  final String? referee;
  final String? serviceJudge;

  MatchInfo({
    required this.type,
    required this.rules,
    required this.teamA,
    required this.teamB,
    this.tournament,
    this.referee,
    this.serviceJudge,
  });
}