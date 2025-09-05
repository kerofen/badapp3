import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../l10n/strings.dart';
import '../../data/db.dart';
import '../../match/models/match_models.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final db = ref.watch(databaseProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.history),
      ),
      body: StreamBuilder<List<Match>>(
        stream: db.matchesDao.watchAllMatches(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final matches = snapshot.data ?? [];

          if (matches.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 64,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    s.emptyHistory,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: matches.length,
            itemBuilder: (context, index) {
              final match = matches[index];
              return FutureBuilder<Map<String, dynamic>?>(
                future: db.matchesDao.getMatchDetails(match.id),
                builder: (context, detailSnapshot) {
                  if (!detailSnapshot.hasData) {
                    return const Card(
                      child: ListTile(
                        leading: CircularProgressIndicator(),
                      ),
                    );
                  }

                  final details = detailSnapshot.data!;
                  final sideA = details['sideA'];
                  final sideB = details['sideB'];
                  final playerA1 = sideA['player1'] as Player?;
                  final playerA2 = sideA['player2'] as Player?;
                  final playerB1 = sideB['player1'] as Player?;
                  final playerB2 = sideB['player2'] as Player?;
                  final setScores = details['setScores'] as List<SetScore>;
                  final stats = details['stats'] as Stat?;

                  final teamAName = match.type == 'double' && playerA2 != null
                      ? '${playerA1?.name ?? 'Team A'} / ${playerA2.name}'
                      : playerA1?.name ?? 'Team A';
                  final teamBName = match.type == 'double' && playerB2 != null
                      ? '${playerB1?.name ?? 'Team B'} / ${playerB2.name}'
                      : playerB1?.name ?? 'Team B';

                  final setsWonA = setScores.where((s) => s.winner == 'A').length;
                  final setsWonB = setScores.where((s) => s.winner == 'B').length;

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: InkWell(
                      onTap: () {
                        context.push('/history/match/${match.id}');
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  match.type == 'single'
                                      ? Icons.person
                                      : Icons.people,
                                  size: 20,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  DateFormat('yyyy/MM/dd HH:mm')
                                      .format(match.createdAt),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const Spacer(),
                                if (match.durationSec != null)
                                  Text(
                                    _formatDuration(match.durationSec!),
                                    style: Theme.of(context).textTheme.bodySmall,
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
                                      Row(
                                        children: [
                                          if (match.winner == 'A')
                                            const Icon(
                                              Icons.emoji_events,
                                              size: 16,
                                              color: Colors.amber,
                                            ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              teamAName,
                                              style: TextStyle(
                                                fontWeight: match.winner == 'A'
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          if (match.winner == 'B')
                                            const Icon(
                                              Icons.emoji_events,
                                              size: 16,
                                              color: Colors.amber,
                                            ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              teamBName,
                                              style: TextStyle(
                                                fontWeight: match.winner == 'B'
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Column(
                                  children: [
                                    Text(
                                      '$setsWonA',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: match.winner == 'A'
                                            ? Theme.of(context).colorScheme.primary
                                            : null,
                                      ),
                                    ),
                                    Text(
                                      '$setsWonB',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: match.winner == 'B'
                                            ? Theme.of(context).colorScheme.primary
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            if (match.tournament != null) ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(
                                    Icons.emoji_events,
                                    size: 16,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    match.tournament!,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  String _formatDuration(int seconds) {
    final duration = Duration(seconds: seconds);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }
}