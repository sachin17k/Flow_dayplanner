import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';

class FocusTimerScreen extends StatelessWidget {
  const FocusTimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 768;

    final timerModeColor = const Color(0xFF8B5CF6); // Focus Purple

    final mins = (state.timeRemaining / 60).floor().toString().padLeft(2, '0');
    final secs = (state.timeRemaining % 60).floor().toString().padLeft(2, '0');

    // Hourglass visual progress value (0.0 to 1.0)
    final progress = state.totalSessionDuration > 0
        ? state.timeRemaining / state.totalSessionDuration
        : 1.0;

    // Sub-title label mapping
    String subLabel = 'READY TO FOCUS';
    if (state.timerState == 'paused') {
      subLabel = 'PAUSED';
    } else if (state.timerState == 'running') {
      subLabel = state.timerMode == 'focus' ? 'FOCUSING...' : 'RESTING...';
    } else if (state.timerMode == 'short-break') {
      subLabel = 'SHORT BREAK';
    } else if (state.timerMode == 'long-break') {
      subLabel = 'LONG BREAK';
    }

    final double ringSize = isDesktop ? 220.0 : 180.0;

    final leftTimerPanel = Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF111625),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Mode select selectors
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildModeBtn(context, state, 'focus', 'Focus (25m)', timerModeColor),
                _buildModeBtn(context, state, 'short-break', 'Short Break', timerModeColor),
                _buildModeBtn(context, state, 'long-break', 'Long Break', timerModeColor),
              ],
            ),
          ),
          const SizedBox(height: 36),

          // Circular countdown indicator
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: ringSize,
                height: ringSize,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                  backgroundColor: Colors.white.withOpacity(0.03),
                  valueColor: AlwaysStoppedAnimation<Color>(timerModeColor),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$mins:$secs',
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: isDesktop ? 40 : 32,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      shadows: [
                        Shadow(color: timerModeColor.withOpacity(0.4), blurRadius: 10),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subLabel,
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                      color: timerModeColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 36),

          // Action controls
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                icon: Icon(state.timerState == 'running' ? Icons.pause : Icons.play_arrow, size: 16),
                label: Text(
                  state.timerState == 'running' 
                      ? 'Pause Hourglass' 
                      : (state.timerState == 'paused' ? 'Resume' : 'Start Focus'),
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: timerModeColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                onPressed: () {
                  state.startPauseTimer();
                },
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.restart_alt, size: 16, color: Colors.white70),
                label: const Text('Reset', style: TextStyle(fontSize: 11, color: Colors.white70)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white10),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                ),
                onPressed: () {
                  state.resetTimer();
                },
              ),
            ],
          ),
        ],
      ),
    );

    final rightStatsPanel = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF111625),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'SESSION STATISTICS',
            style: TextStyle(fontFamily: 'Orbitron', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white70),
          ),
          const SizedBox(height: 12),
          
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black26,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white10),
            ),
            child: Column(
              children: [
                Text(
                  '${state.profile.skills['focus']!.count}',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: timerModeColor,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Focus Hourglasses Completed',
                  style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          
          const Text(
            'TODAY\'S CHRONICLE LOG',
            style: TextStyle(fontFamily: 'Orbitron', fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white54),
          ),
          const SizedBox(height: 8),

          if (isDesktop)
            Expanded(
              child: state.profile.skills['focus']!.count == 0
                  ? const Center(
                      child: Text(
                        'No focus sessions recorded today yet.',
                        style: TextStyle(color: Colors.white30, fontSize: 11, fontStyle: FontStyle.italic),
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: state.profile.skills['focus']!.count,
                      itemBuilder: (context, index) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0A0E17),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: timerModeColor.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: timerModeColor.withOpacity(0.4)),
                                    ),
                                    child: Text(
                                      'FOCUS',
                                      style: TextStyle(fontFamily: 'Orbitron', fontSize: 8, color: timerModeColor, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text('Hourglass cleared', style: TextStyle(color: Colors.white, fontSize: 11)),
                                ],
                              ),
                              const Text('Success', style: TextStyle(color: Color(0xFF10B981), fontSize: 10, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        );
                      },
                    ),
            )
          else
            state.profile.skills['focus']!.count == 0
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'No focus sessions recorded today yet.',
                        style: TextStyle(color: Colors.white30, fontSize: 11, fontStyle: FontStyle.italic),
                      ),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.profile.skills['focus']!.count,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A0E17),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: timerModeColor.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: timerModeColor.withOpacity(0.4)),
                                  ),
                                  child: Text(
                                    'FOCUS',
                                    style: TextStyle(fontFamily: 'Orbitron', fontSize: 8, color: timerModeColor, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text('Hourglass cleared', style: TextStyle(color: Colors.white, fontSize: 11)),
                              ],
                            ),
                            const Text('Success', style: TextStyle(color: Color(0xFF10B981), fontSize: 10, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      );
                    },
                  ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Focus Hourglass',
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Attune your mind. Complete 25-minute sprints to claim focus attributes.',
                style: TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Expanded(
            child: isDesktop
                ? Row(
                    children: [
                      Expanded(flex: 12, child: leftTimerPanel),
                      const SizedBox(width: 16),
                      Expanded(flex: 10, child: rightStatsPanel),
                    ],
                  )
                : SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        leftTimerPanel,
                        const SizedBox(height: 16),
                        rightStatsPanel,
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeBtn(BuildContext context, AppState state, String mode, String label, Color themeColor) {
    final isActive = state.timerMode == mode;
    return GestureDetector(
      onTap: () {
        if (state.timerState == 'running') {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Interrupt focus?'),
              content: const Text('Are you sure you want to stop the active timer? Gained XP will be lost.'),
              actions: [
                TextButton(
                  child: const Text('No'),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                TextButton(
                  child: const Text('Yes, stop'),
                  onPressed: () {
                    Navigator.of(context).pop();
                    state.setTimerMode(mode);
                  },
                ),
              ],
            ),
          );
        } else {
          state.setTimerMode(mode);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? themeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? Colors.white : Colors.white54,
            fontWeight: FontWeight.bold,
            fontSize: 10,
          ),
        ),
      ),
    );
  }
}
