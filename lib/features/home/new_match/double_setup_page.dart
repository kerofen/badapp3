import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../l10n/strings.dart';
import '../../../match/models/match_models.dart';
import 'player_picker.dart';

class DoubleSetupPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> matchConfig;

  const DoubleSetupPage({super.key, required this.matchConfig});

  @override
  ConsumerState<DoubleSetupPage> createState() => _DoubleSetupPageState();
}

class _DoubleSetupPageState extends ConsumerState<DoubleSetupPage> {
  PlayerInfo? playerA1;
  PlayerInfo? playerA2;
  PlayerInfo? playerB1;
  PlayerInfo? playerB2;
  String? teamAName;
  String? teamBName;
  int currentStep = 0;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final rules = widget.matchConfig['rules'] as MatchRules;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.doubles),
      ),
      body: Stepper(
        currentStep: currentStep,
        onStepContinue: () {
          if (currentStep == 0) {
            if (playerA1 != null && playerA2 != null) {
              setState(() {
                currentStep = 1;
              });
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${s.selectPlayer} - ${s.sideA}')),
              );
            }
          } else if (currentStep == 1) {
            if (playerB1 != null && playerB2 != null) {
              _startMatch();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${s.selectPlayer} - ${s.sideB}')),
              );
            }
          }
        },
        onStepCancel: () {
          if (currentStep > 0) {
            setState(() {
              currentStep--;
            });
          } else {
            context.pop();
          }
        },
        controlsBuilder: (context, details) {
          return Row(
            children: [
              if (currentStep == 1 && playerB1 != null && playerB2 != null)
                ElevatedButton(
                  onPressed: details.onStepContinue,
                  child: Text(s.startMatch),
                )
              else
                ElevatedButton(
                  onPressed: details.onStepContinue,
                  child: Text(s.next),
                ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: details.onStepCancel,
                child: Text(currentStep == 0 ? s.cancel : s.back),
              ),
            ],
          );
        },
        steps: [
          Step(
            title: Text('${s.sideA} - ${s.teamName}'),
            content: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    labelText: s.teamName,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.group),
                  ),
                  onChanged: (value) {
                    setState(() {
                      teamAName = value.isEmpty ? null : value;
                    });
                  },
                ),
                const SizedBox(height: 16),
                PlayerPicker(
                  label: '${s.player1}',
                  useCountry: rules.useCountry,
                  useSeed: rules.useSeed,
                  onPlayerSelected: (player) {
                    setState(() {
                      playerA1 = player;
                    });
                  },
                  selectedPlayer: playerA1,
                ),
                const SizedBox(height: 16),
                PlayerPicker(
                  label: '${s.player2}',
                  useCountry: rules.useCountry,
                  useSeed: false,
                  onPlayerSelected: (player) {
                    setState(() {
                      playerA2 = player;
                    });
                  },
                  selectedPlayer: playerA2,
                ),
              ],
            ),
            isActive: currentStep == 0,
            state: (playerA1 != null && playerA2 != null)
                ? StepState.complete
                : StepState.indexed,
          ),
          Step(
            title: Text('${s.sideB} - ${s.teamName}'),
            content: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    labelText: s.teamName,
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.group),
                  ),
                  onChanged: (value) {
                    setState(() {
                      teamBName = value.isEmpty ? null : value;
                    });
                  },
                ),
                const SizedBox(height: 16),
                PlayerPicker(
                  label: '${s.player1}',
                  useCountry: rules.useCountry,
                  useSeed: rules.useSeed,
                  onPlayerSelected: (player) {
                    setState(() {
                      playerB1 = player;
                    });
                  },
                  selectedPlayer: playerB1,
                ),
                const SizedBox(height: 16),
                PlayerPicker(
                  label: '${s.player2}',
                  useCountry: rules.useCountry,
                  useSeed: false,
                  onPlayerSelected: (player) {
                    setState(() {
                      playerB2 = player;
                    });
                  },
                  selectedPlayer: playerB2,
                ),
              ],
            ),
            isActive: currentStep == 1,
            state: (playerB1 != null && playerB2 != null)
                ? StepState.complete
                : StepState.indexed,
          ),
        ],
      ),
    );
  }

  void _startMatch() {
    final matchData = {
      ...widget.matchConfig,
      'teamA': TeamInfo(
        player1: playerA1!,
        player2: playerA2,
        teamName: teamAName,
      ),
      'teamB': TeamInfo(
        player1: playerB1!,
        player2: playerB2,
        teamName: teamBName,
      ),
    };

    context.go('/scoring', extra: matchData);
  }
}