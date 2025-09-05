import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../l10n/strings.dart';
import '../../../match/models/match_models.dart';

final matchTypeProvider = StateProvider<MatchType>((ref) => MatchType.single);
final matchRulesProvider = StateProvider<MatchRules>((ref) => const MatchRules());
final tournamentNameProvider = StateProvider<String?>((ref) => null);
final refereeNameProvider = StateProvider<String?>((ref) => null);
final serviceJudgeProvider = StateProvider<String?>((ref) => null);

class NewMatchScreen extends ConsumerWidget {
  const NewMatchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final matchType = ref.watch(matchTypeProvider);
    final rules = ref.watch(matchRulesProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.newMatch),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.matchType,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<MatchType>(
                      segments: [
                        ButtonSegment(
                          value: MatchType.single,
                          label: Text(s.singles),
                          icon: const Icon(Icons.person),
                        ),
                        ButtonSegment(
                          value: MatchType.double,
                          label: Text(s.doubles),
                          icon: const Icon(Icons.people),
                        ),
                      ],
                      selected: {matchType},
                      onSelectionChanged: (Set<MatchType> selected) {
                        ref.read(matchTypeProvider.notifier).state = selected.first;
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.rulesSettings,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text(s.maxGames),
                        ),
                        SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(value: 1, label: Text('1')),
                            ButtonSegment(value: 3, label: Text('3')),
                            ButtonSegment(value: 5, label: Text('5')),
                          ],
                          selected: {rules.maxGames},
                          onSelectionChanged: (Set<int> selected) {
                            ref.read(matchRulesProvider.notifier).state =
                                rules.copyWith(maxGames: selected.first);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Text(s.pointsPerGame),
                        ),
                        SizedBox(
                          width: 100,
                          child: DropdownButtonFormField<int>(
                            value: rules.pointsPerGame,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 12),
                            ),
                            items: List.generate(21, (i) => i + 1)
                                .map((i) => DropdownMenuItem(
                                      value: i,
                                      child: Text(i.toString()),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                ref.read(matchRulesProvider.notifier).state =
                                    rules.copyWith(pointsPerGame: value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: Text(s.deuce),
                      value: rules.deuce,
                      onChanged: (value) {
                        ref.read(matchRulesProvider.notifier).state =
                            rules.copyWith(deuce: value);
                      },
                    ),
                    SwitchListTile(
                      title: Text(s.seed),
                      value: rules.useSeed,
                      onChanged: (value) {
                        ref.read(matchRulesProvider.notifier).state =
                            rules.copyWith(useSeed: value);
                      },
                    ),
                    SwitchListTile(
                      title: Text(s.useCountry),
                      value: rules.useCountry,
                      onChanged: (value) {
                        ref.read(matchRulesProvider.notifier).state =
                            rules.copyWith(useCountry: value);
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      decoration: InputDecoration(
                        labelText: s.tournamentName,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.emoji_events),
                      ),
                      onChanged: (value) {
                        ref.read(tournamentNameProvider.notifier).state =
                            value.isEmpty ? null : value;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      decoration: InputDecoration(
                        labelText: s.refereeName,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                      onChanged: (value) {
                        ref.read(refereeNameProvider.notifier).state =
                            value.isEmpty ? null : value;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      decoration: InputDecoration(
                        labelText: s.serviceJudge,
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.person_outline),
                      ),
                      onChanged: (value) {
                        ref.read(serviceJudgeProvider.notifier).state =
                            value.isEmpty ? null : value;
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  final matchConfig = {
                    'type': matchType,
                    'rules': rules,
                    'tournament': ref.read(tournamentNameProvider),
                    'referee': ref.read(refereeNameProvider),
                    'serviceJudge': ref.read(serviceJudgeProvider),
                  };

                  if (matchType == MatchType.single) {
                    context.push('/new-match/single-setup', extra: matchConfig);
                  } else {
                    context.push('/new-match/double-setup', extra: matchConfig);
                  }
                },
                child: Text(s.next),
              ),
            ),
          ],
        ),
      ),
    );
  }
}