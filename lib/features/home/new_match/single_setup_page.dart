import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../l10n/strings.dart';
import '../../../match/models/match_models.dart';
import 'player_picker.dart';

class SingleSetupPage extends ConsumerStatefulWidget {
  final Map<String, dynamic> matchConfig;

  const SingleSetupPage({super.key, required this.matchConfig});

  @override
  ConsumerState<SingleSetupPage> createState() => _SingleSetupPageState();
}

class _SingleSetupPageState extends ConsumerState<SingleSetupPage> {
  PlayerInfo? playerA;
  PlayerInfo? playerB;
  int currentStep = 0;

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final rules = widget.matchConfig['rules'] as MatchRules;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.singles),
      ),
      body: Stepper(
        currentStep: currentStep,
        onStepContinue: () {
          if (currentStep == 0) {
            if (playerA != null) {
              setState(() {
                currentStep = 1;
              });
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${s.selectPlayer} - ${s.sideA}')),
              );
            }
          } else if (currentStep == 1) {
            if (playerB != null) {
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
              if (currentStep == 1 && playerB != null)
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
            title: Text(s.sideA),
            content: PlayerPicker(
              label: '${s.sideA} - ${s.playerName}',
              useCountry: rules.useCountry,
              useSeed: rules.useSeed,
              onPlayerSelected: (player) {
                setState(() {
                  playerA = player;
                });
              },
              selectedPlayer: playerA,
            ),
            isActive: currentStep == 0,
            state: playerA != null ? StepState.complete : StepState.indexed,
          ),
          Step(
            title: Text(s.sideB),
            content: PlayerPicker(
              label: '${s.sideB} - ${s.playerName}',
              useCountry: rules.useCountry,
              useSeed: rules.useSeed,
              onPlayerSelected: (player) {
                setState(() {
                  playerB = player;
                });
              },
              selectedPlayer: playerB,
            ),
            isActive: currentStep == 1,
            state: playerB != null ? StepState.complete : StepState.indexed,
          ),
        ],
      ),
    );
  }

  void _startMatch() {
    final matchData = {
      ...widget.matchConfig,
      'teamA': TeamInfo(player1: playerA!),
      'teamB': TeamInfo(player1: playerB!),
    };

    context.go('/scoring', extra: matchData);
  }
}