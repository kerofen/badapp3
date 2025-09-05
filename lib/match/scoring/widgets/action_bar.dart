import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../l10n/strings.dart';
import '../../../services/asr_service.dart';
import '../../models/match_models.dart';

class ActionBar extends ConsumerWidget {
  final MatchState matchState;
  final VoidCallback onUndo;
  final VoidCallback onRedo;

  const ActionBar({
    super.key,
    required this.matchState,
    required this.onUndo,
    required this.onRedo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final asrService = ref.watch(asrServiceProvider);

    return Container(
      height: 56,
      color: Theme.of(context).colorScheme.surfaceVariant,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            onPressed: matchState.isCompleted ? null : onUndo,
            icon: const Icon(Icons.undo),
            tooltip: s.undo,
          ),
          IconButton(
            onPressed: matchState.isCompleted ? null : onRedo,
            icon: const Icon(Icons.redo),
            tooltip: s.redo,
          ),
          IconButton(
            onPressed: matchState.isCompleted ? null : () {
              _showCorrectionDialog(context, ref);
            },
            icon: const Icon(Icons.edit),
            tooltip: s.correction,
          ),
          IconButton(
            onPressed: () {
              _showAnnouncementLog(context, ref);
            },
            icon: const Icon(Icons.list_alt),
            tooltip: s.announcementLog,
          ),
          if (asrService.isAvailable)
            IconButton(
              onPressed: matchState.isCompleted ? null : () {
                if (asrService.isListening) {
                  asrService.stopListening();
                } else {
                  asrService.startListening();
                }
              },
              icon: Icon(
                asrService.isListening ? Icons.mic : Icons.mic_off,
                color: asrService.isListening ? Colors.red : null,
              ),
              tooltip: s.voiceRecognition,
            ),
          PopupMenuButton(
            icon: const Icon(Icons.more_vert),
            itemBuilder: (context) => [
              PopupMenuItem(
                child: ListTile(
                  leading: const Icon(Icons.rotate_left),
                  title: Text('Court Rotation'),
                  dense: true,
                ),
                onTap: () {
                  // TODO: Implement court rotation
                },
              ),
              PopupMenuItem(
                child: ListTile(
                  leading: const Icon(Icons.sports),
                  title: Text('Service Change'),
                  dense: true,
                ),
                onTap: () {
                  // TODO: Implement service change
                },
              ),
              PopupMenuItem(
                child: ListTile(
                  leading: const Icon(Icons.close),
                  title: Text('End Match'),
                  dense: true,
                ),
                onTap: () {
                  _confirmEndMatch(context, ref);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showCorrectionDialog(BuildContext context, WidgetRef ref) {
    final s = ref.read(stringsProvider);
    int scoreA = ref.read(matchStateProvider)!.scoreA;
    int scoreB = ref.read(matchStateProvider)!.scoreB;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.correction),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text('${s.sideA}:'),
                      TextFormField(
                        initialValue: scoreA.toString(),
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        onChanged: (value) {
                          scoreA = int.tryParse(value) ?? scoreA;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    children: [
                      Text('${s.sideB}:'),
                      TextFormField(
                        initialValue: scoreB.toString(),
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        onChanged: (value) {
                          scoreB = int.tryParse(value) ?? scoreB;
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Implement score correction
              Navigator.pop(context);
            },
            child: Text(s.save),
          ),
        ],
      ),
    );
  }

  void _showAnnouncementLog(BuildContext context, WidgetRef ref) {
    final s = ref.read(stringsProvider);
    
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.announcementLog,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const Divider(),
            Expanded(
              child: ListView(
                children: [
                  // TODO: Implement announcement log
                  ListTile(
                    leading: const Icon(Icons.play_arrow),
                    title: Text('Love all. Play.'),
                    subtitle: Text('00:00'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmEndMatch(BuildContext context, WidgetRef ref) {
    final s = ref.read(stringsProvider);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('End Match?'),
        content: Text('Are you sure you want to end this match?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.of(context).pop();
            },
            child: Text(s.confirm),
          ),
        ],
      ),
    );
  }
}