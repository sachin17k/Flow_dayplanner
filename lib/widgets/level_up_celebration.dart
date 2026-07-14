import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';

class LevelUpCelebration extends StatelessWidget {
  final int level;

  const LevelUpCelebration({super.key, required this.level});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context, listen: false);
    final rank = state.getRankTitle(level);

    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
      },
      child: Material(
        color: Colors.black87,
        type: MaterialType.transparency,
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Sparkles / Stars
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('🌟', style: TextStyle(fontSize: 28)),
                    SizedBox(width: 8),
                    Text('✨', style: TextStyle(fontSize: 34)),
                    SizedBox(width: 8),
                    Text('🌟', style: TextStyle(fontSize: 28)),
                  ],
                ),
                const SizedBox(height: 12),
                
                // LEVEL UP title
                const Text(
                  'LEVEL UP!',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    color: Color(0xFF10B981),
                    shadows: [
                      Shadow(
                        color: Color(0xAA10B981),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                
                const Text(
                  'You have transcended to',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                
                // Level number display
                Text(
                  'Level $level',
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.white24,
                        blurRadius: 10,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                
                // New Rank Title
                Text(
                  rank,
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFEC4899),
                  ),
                ),
                const SizedBox(height: 48),
                
                const Text(
                  'Tap anywhere to continue',
                  style: TextStyle(
                    color: Colors.white30,
                    fontSize: 10,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
