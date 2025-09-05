import 'package:flutter/material.dart';
import '../../models/match_models.dart';

class CourtView extends StatelessWidget {
  final MatchState matchState;
  final TeamInfo teamA;
  final TeamInfo teamB;

  const CourtView({
    super.key,
    required this.matchState,
    required this.teamA,
    required this.teamB,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.green.shade700, width: 3),
        color: Colors.green.shade50,
      ),
      child: Column(
        children: [
          Expanded(
            child: _buildCourtSide(
              context,
              teamB,
              Side.B,
              matchState.scoreB,
              matchState.currentServer == Side.B,
            ),
          ),
          Container(
            height: 3,
            color: Colors.white,
          ),
          Expanded(
            child: _buildCourtSide(
              context,
              teamA,
              Side.A,
              matchState.scoreA,
              matchState.currentServer == Side.A,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCourtSide(
    BuildContext context,
    TeamInfo team,
    Side side,
    int score,
    bool isServing,
  ) {
    final isDouble = matchState.type == MatchType.double;

    return Container(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          if (isDouble) ...[
            Expanded(
              child: _buildPlayerBox(
                context,
                team.player1.name,
                team.player1.countryCode,
                isServing && matchState.currentServerPosition == 
                    (side == Side.A ? Server.A1 : Server.B1),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: _buildPlayerBox(
                context,
                team.player2?.name ?? '',
                team.player2?.countryCode,
                isServing && matchState.currentServerPosition ==
                    (side == Side.A ? Server.A2 : Server.B2),
              ),
            ),
          ] else
            Expanded(
              child: _buildPlayerBox(
                context,
                team.player1.name,
                team.player1.countryCode,
                isServing,
              ),
            ),
          const SizedBox(width: 16),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: side == Side.A 
                  ? Colors.blue.shade100 
                  : Colors.red.shade100,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: side == Side.A 
                    ? Colors.blue.shade700 
                    : Colors.red.shade700,
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                score.toString(),
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: side == Side.A 
                      ? Colors.blue.shade700 
                      : Colors.red.shade700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerBox(
    BuildContext context,
    String name,
    String? countryCode,
    bool isServing,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isServing ? Colors.yellow.shade200 : Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: isServing ? Colors.yellow.shade700 : Colors.grey.shade400,
          width: isServing ? 2 : 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isServing)
            Icon(
              Icons.sports_baseball,
              color: Colors.yellow.shade700,
              size: 20,
            ),
          if (countryCode != null) ...[
            Container(
              width: 32,
              height: 20,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade400),
                borderRadius: BorderRadius.circular(2),
              ),
              child: Center(
                child: Text(
                  countryCode,
                  style: const TextStyle(fontSize: 10),
                ),
              ),
            ),
            const SizedBox(height: 4),
          ],
          Text(
            name,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isServing ? FontWeight.bold : FontWeight.normal,
            ),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}