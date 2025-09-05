import 'package:flutter/material.dart';
import '../../models/match_models.dart';

class LargeScoreButtons extends StatelessWidget {
  final MatchState matchState;
  final VoidCallback onScoreA;
  final VoidCallback onScoreB;

  const LargeScoreButtons({
    super.key,
    required this.matchState,
    required this.onScoreA,
    required this.onScoreB,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = matchState.isCompleted || matchState.isIntervalActive;

    return Container(
      height: 120,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: Colors.blue.shade600,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: isDisabled ? null : onScoreA,
                onLongPress: isDisabled ? null : () {
                  // TODO: Implement -1 on long press
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.blue.shade800,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_circle_outline,
                        size: 48,
                        color: isDisabled 
                            ? Colors.white.withOpacity(0.3)
                            : Colors.white,
                      ),
                      Text(
                        '+1',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: isDisabled 
                              ? Colors.white.withOpacity(0.3)
                              : Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Material(
              color: Colors.red.shade600,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: isDisabled ? null : onScoreB,
                onLongPress: isDisabled ? null : () {
                  // TODO: Implement -1 on long press
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.red.shade800,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_circle_outline,
                        size: 48,
                        color: isDisabled 
                            ? Colors.white.withOpacity(0.3)
                            : Colors.white,
                      ),
                      Text(
                        '+1',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: isDisabled 
                              ? Colors.white.withOpacity(0.3)
                              : Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}