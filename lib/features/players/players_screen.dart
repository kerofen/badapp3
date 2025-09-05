import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../l10n/strings.dart';
import '../../data/db.dart';

class PlayersScreen extends ConsumerWidget {
  const PlayersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final db = ref.watch(databaseProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.players),
        actions: [
          IconButton(
            onPressed: () {
              context.push('/players/edit/new');
            },
            icon: const Icon(Icons.add),
            tooltip: s.addPlayer,
          ),
        ],
      ),
      body: StreamBuilder<List<Player>>(
        stream: db.playersDao.watchAllPlayers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final players = snapshot.data ?? [];

          if (players.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    s.emptyPlayers,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      context.push('/players/edit/new');
                    },
                    icon: const Icon(Icons.add),
                    label: Text(s.addPlayer),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: players.length,
            itemBuilder: (context, index) {
              final player = players[index];
              
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(
                      player.name.isNotEmpty ? player.name[0].toUpperCase() : '?',
                    ),
                  ),
                  title: Text(player.name),
                  subtitle: player.countryCode != null
                      ? Row(
                          children: [
                            Container(
                              width: 24,
                              height: 16,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade400),
                                borderRadius: BorderRadius.circular(2),
                              ),
                              child: Center(
                                child: Text(
                                  player.countryCode!,
                                  style: const TextStyle(fontSize: 10),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(_getCountryName(player.countryCode!)),
                          ],
                        )
                      : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () {
                          context.push('/players/edit/${player.id}');
                        },
                        icon: const Icon(Icons.edit),
                        tooltip: s.editPlayer,
                      ),
                      IconButton(
                        onPressed: () => _confirmDelete(context, ref, player),
                        icon: const Icon(Icons.delete, color: Colors.red),
                        tooltip: s.deletePlayer,
                      ),
                    ],
                  ),
                  onTap: () {
                    context.push('/players/edit/${player.id}');
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push('/players/edit/new');
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  String _getCountryName(String code) {
    final countries = {
      'JP': '日本',
      'CN': '中国',
      'KR': '韓国',
      'ID': 'インドネシア',
      'MY': 'マレーシア',
      'TH': 'タイ',
      'IN': 'インド',
      'DK': 'デンマーク',
      'TW': '台湾',
      'US': 'アメリカ',
      'GB': 'イギリス',
      'SG': 'シンガポール',
      'ES': 'スペイン',
      'FR': 'フランス',
      'DE': 'ドイツ',
    };
    return countries[code] ?? code;
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Player player) async {
    final s = ref.read(stringsProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.deletePlayer),
        content: Text('${player.name}を削除しますか？'),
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
            child: Text(s.deletePlayer),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final db = ref.read(databaseProvider);
      await db.playersDao.deletePlayer(player.id);
    }
  }
}