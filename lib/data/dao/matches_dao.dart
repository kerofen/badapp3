import 'package:drift/drift.dart';
import 'dart:convert';
import '../db.dart';

part 'matches_dao.g.dart';

@DriftAccessor(tables: [Matches, MatchSides, SetScores, Stats])
class MatchesDao extends DatabaseAccessor<AppDatabase> with _$MatchesDaoMixin {
  MatchesDao(AppDatabase db) : super(db);

  Future<List<Match>> getAllMatches() {
    return (select(matches)
      ..orderBy([(m) => OrderingTerm.desc(m.createdAt)]))
      .get();
  }

  Stream<List<Match>> watchAllMatches() {
    return (select(matches)
      ..orderBy([(m) => OrderingTerm.desc(m.createdAt)]))
      .watch();
  }

  Future<Match?> getMatchById(int id) =>
      (select(matches)..where((m) => m.id.equals(id))).getSingleOrNull();

  Future<int> createMatch(MatchesCompanion match) =>
      into(matches).insert(match);

  Future<bool> updateMatch(Match match) =>
      update(matches).replace(match);

  Future<int> deleteMatch(int id) => transaction(() async {
    await (delete(matchSides)..where((ms) => ms.matchId.equals(id))).go();
    await (delete(setScores)..where((ss) => ss.matchId.equals(id))).go();
    await (delete(stats)..where((s) => s.matchId.equals(id))).go();
    return await (delete(matches)..where((m) => m.id.equals(id))).go();
  });

  Future<int> insertMatchSide(MatchSidesCompanion side) =>
      into(matchSides).insert(side);

  Future<List<MatchSide>> getMatchSides(int matchId) {
    return (select(matchSides)
      ..where((ms) => ms.matchId.equals(matchId))
      ..orderBy([(ms) => OrderingTerm.asc(ms.side)]))
      .get();
  }

  Future<int> insertSetScore(SetScoresCompanion setScore) =>
      into(setScores).insert(setScore);

  Future<List<SetScore>> getSetScores(int matchId) {
    return (select(setScores)
      ..where((ss) => ss.matchId.equals(matchId))
      ..orderBy([(ss) => OrderingTerm.asc(ss.setIndex)]))
      .get();
  }

  Future<bool> updateSetScore(SetScore score) =>
      update(setScores).replace(score);

  Future<SetScore?> getCurrentSet(int matchId) {
    return (select(setScores)
      ..where((ss) => ss.matchId.equals(matchId) & ss.isCompleted.equals(false))
      ..orderBy([(ss) => OrderingTerm.desc(ss.setIndex)])
      ..limit(1))
      .getSingleOrNull();
  }

  Future<int> insertOrUpdateStats(int matchId, StatsCompanion statsData) async {
    final existing = await (select(stats)
      ..where((s) => s.matchId.equals(matchId)))
      .getSingleOrNull();
    
    if (existing != null) {
      return await (update(stats)
        ..where((s) => s.id.equals(existing.id)))
        .write(statsData);
    } else {
      return await into(stats).insert(statsData);
    }
  }

  Future<Stat?> getMatchStats(int matchId) {
    return (select(stats)..where((s) => s.matchId.equals(matchId)))
        .getSingleOrNull();
  }

  Stream<List<SetScore>> watchSetScores(int matchId) {
    return (select(setScores)
      ..where((ss) => ss.matchId.equals(matchId))
      ..orderBy([(ss) => OrderingTerm.asc(ss.setIndex)]))
      .watch();
  }

  Future<Map<String, dynamic>?> getMatchDetails(int matchId) async {
    final match = await getMatchById(matchId);
    if (match == null) return null;

    final sides = await getMatchSides(matchId);
    final scores = await getSetScores(matchId);
    final matchStats = await getMatchStats(matchId);

    final sideA = sides.firstWhere((s) => s.side == 'A');
    final sideB = sides.firstWhere((s) => s.side == 'B');

    Player? playerA1, playerA2, playerB1, playerB2;
    if (sideA.player1Id != null) {
      playerA1 = await db.playersDao.getPlayerById(sideA.player1Id!);
    }
    if (sideA.player2Id != null) {
      playerA2 = await db.playersDao.getPlayerById(sideA.player2Id!);
    }
    if (sideB.player1Id != null) {
      playerB1 = await db.playersDao.getPlayerById(sideB.player1Id!);
    }
    if (sideB.player2Id != null) {
      playerB2 = await db.playersDao.getPlayerById(sideB.player2Id!);
    }

    return {
      'match': match,
      'sideA': {
        'side': sideA,
        'player1': playerA1,
        'player2': playerA2,
      },
      'sideB': {
        'side': sideB,
        'player1': playerB1,
        'player2': playerB2,
      },
      'setScores': scores,
      'stats': matchStats,
    };
  }

  Future<List<Match>> getRecentMatches(int limit) {
    return (select(matches)
      ..orderBy([(m) => OrderingTerm.desc(m.createdAt)])
      ..limit(limit))
      .get();
  }

  Future<List<Match>> getMatchesByType(String type) {
    return (select(matches)
      ..where((m) => m.type.equals(type))
      ..orderBy([(m) => OrderingTerm.desc(m.createdAt)]))
      .get();
  }

  Future<int> getMatchCount() async {
    final countExp = matches.id.count();
    final query = selectOnly(matches)..addColumns([countExp]);
    final result = await query.getSingle();
    return result.read(countExp) ?? 0;
  }
}