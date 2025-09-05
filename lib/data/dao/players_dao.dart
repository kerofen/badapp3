import 'package:drift/drift.dart';
import '../db.dart';

part 'players_dao.g.dart';

@DriftAccessor(tables: [Players])
class PlayersDao extends DatabaseAccessor<AppDatabase> with _$PlayersDaoMixin {
  PlayersDao(AppDatabase db) : super(db);

  Future<List<Player>> getAllPlayers() => select(players).get();

  Stream<List<Player>> watchAllPlayers() => select(players).watch();

  Future<Player?> getPlayerById(int id) =>
      (select(players)..where((p) => p.id.equals(id))).getSingleOrNull();

  Future<int> insertPlayer(PlayersCompanion player) =>
      into(players).insert(player);

  Future<bool> updatePlayer(Player player) =>
      update(players).replace(player);

  Future<int> deletePlayer(int id) =>
      (delete(players)..where((p) => p.id.equals(id))).go();

  Future<List<Player>> searchPlayersByName(String query) {
    return (select(players)
      ..where((p) => p.name.like('%$query%'))
      ..orderBy([(p) => OrderingTerm.asc(p.name)]))
      .get();
  }

  Future<List<Player>> getPlayersByCountry(String countryCode) {
    return (select(players)
      ..where((p) => p.countryCode.equals(countryCode))
      ..orderBy([(p) => OrderingTerm.asc(p.name)]))
      .get();
  }

  Future<int> getPlayerCount() async {
    final countExp = players.id.count();
    final query = selectOnly(players)..addColumns([countExp]);
    final result = await query.getSingle();
    return result.read(countExp) ?? 0;
  }

  Future<void> deleteAllPlayers() => delete(players).go();
}