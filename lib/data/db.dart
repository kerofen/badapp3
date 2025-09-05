import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dao/players_dao.dart';
import 'dao/matches_dao.dart';

part 'db.g.dart';

class Players extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 100)();
  TextColumn get countryCode => text().nullable().withLength(min: 2, max: 2)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Matches extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get type => text().check(type.isIn(['single', 'double']))();
  TextColumn get rules => text()();
  TextColumn get tournament => text().nullable()();
  TextColumn get referee => text().nullable()();
  TextColumn get serviceJudge => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get durationSec => integer().nullable()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  TextColumn get winner => text().nullable()();
}

class MatchSides extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get matchId => integer().references(Matches, #id)();
  TextColumn get side => text().check(side.isIn(['A', 'B']))();
  IntColumn get player1Id => integer().nullable().references(Players, #id)();
  IntColumn get player2Id => integer().nullable().references(Players, #id)();
  TextColumn get countryCode => text().nullable().withLength(min: 2, max: 2)();
  IntColumn get seed => integer().nullable()();
  TextColumn get teamName => text().nullable()();
}

class SetScores extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get matchId => integer().references(Matches, #id)();
  IntColumn get setIndex => integer()();
  IntColumn get aPoints => integer().withDefault(const Constant(0))();
  IntColumn get bPoints => integer().withDefault(const Constant(0))();
  IntColumn get durationSec => integer().nullable()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  TextColumn get winner => text().nullable()();
}

class Stats extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get matchId => integer().references(Matches, #id)();
  IntColumn get aMatchPoints => integer().withDefault(const Constant(0))();
  IntColumn get aLongestStreak => integer().withDefault(const Constant(0))();
  IntColumn get aServePoints => integer().withDefault(const Constant(0))();
  IntColumn get aTotalPoints => integer().withDefault(const Constant(0))();
  IntColumn get bMatchPoints => integer().withDefault(const Constant(0))();
  IntColumn get bLongestStreak => integer().withDefault(const Constant(0))();
  IntColumn get bServePoints => integer().withDefault(const Constant(0))();
  IntColumn get bTotalPoints => integer().withDefault(const Constant(0))();
}

@DriftDatabase(
  tables: [Players, Matches, MatchSides, SetScores, Stats],
  daos: [PlayersDao, MatchesDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'badminton_scorer');
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
    },
    onUpgrade: (Migrator m, int from, int to) async {
    },
  );
}

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});