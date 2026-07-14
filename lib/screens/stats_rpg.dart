import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/task.dart';
import '../models/schedule_block.dart';

class StatsRpgScreen extends StatefulWidget {
  const StatsRpgScreen({super.key});

  @override
  State<StatsRpgScreen> createState() => _StatsRpgScreenState();
}

class _StatsRpgScreenState extends State<StatsRpgScreen> {
  final _nameController = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = Provider.of<AppState>(context, listen: false);
    _nameController.text = state.profile.name;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Widget _buildSkillCard({
    required String name,
    required String desc,
    required int level,
    required int xp,
    required int count,
    required int requiredXp,
    required Color color,
  }) {
    final pct = requiredXp > 0 ? (xp / requiredXp).clamp(0.0, 1.0) : 1.0;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x08FFFFFF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: TextStyle(
                  fontFamily: 'Orbitron',
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  border: Border.all(color: color.withOpacity(0.3)),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Lv $level',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(desc, style: const TextStyle(fontSize: 10, color: Colors.white54)),
          const SizedBox(height: 8),
          
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              height: 6,
              child: LinearProgressIndicator(
                value: pct,
                backgroundColor: Colors.white.withOpacity(0.05),
                color: color,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$xp / $requiredXp XP ($count total completed)',
            textAlign: TextAlign.right,
            style: const TextStyle(fontFamily: 'Orbitron', fontSize: 8, color: Colors.white30),
          ),
        ],
      ),
    );
  }

  void _showScrollDialog(BuildContext context, AppState state) {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF111625),
        title: const Text('Inscribe Custom Scroll', style: TextStyle(fontFamily: 'Orbitron', fontSize: 14, color: Color(0xFFFBBF24))),
        content: TextField(
          controller: textController,
          style: const TextStyle(fontSize: 12),
          decoration: const InputDecoration(
            hintText: 'e.g. Play video game 1 hr, Eat ice cream...',
            fillColor: Color(0xFF0A0E17),
            filled: true,
          ),
        ),
        actions: [
          TextButton(
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
            onPressed: () => Navigator.of(context).pop(),
          ),
          TextButton(
            child: const Text('Purchase', style: TextStyle(color: Color(0xFFFBBF24))),
            onPressed: () {
              final text = textController.text.trim();
              if (text.isNotEmpty) {
                state.purchaseItem('scroll', 30);
                if (state.profile.gold >= 0) { // If gold deduct succeeds
                  state.addCustomScroll(text);
                }
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);
    final themeColor = Theme.of(context).colorScheme.primary;
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 768;

    // Attributes Panel content
    final attributesPane = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'RPG CHARACTER ATTRIBUTES',
          style: TextStyle(fontFamily: 'Orbitron', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white70),
        ),
        const SizedBox(height: 12),
        
        _buildSkillCard(
          name: '🔮 STRUCTURE',
          desc: 'Anchors scheduled calendar blocks. Raised by timeline events.',
          level: state.profile.skills['structure']!.level,
          xp: state.profile.skills['structure']!.xp,
          count: state.profile.skills['structure']!.count,
          requiredXp: state.getRequiredSkillXp(state.profile.skills['structure']!.level),
          color: const Color(0xFF06B6D4),
        ),
        _buildSkillCard(
          name: '⚡ DISCIPLINE',
          desc: 'Quest list daily checklists. Raised by quest journal updates.',
          level: state.profile.skills['discipline']!.level,
          xp: state.profile.skills['discipline']!.xp,
          count: state.profile.skills['discipline']!.count,
          requiredXp: state.getRequiredSkillXp(state.profile.skills['discipline']!.level),
          color: const Color(0xFFF59E0B),
        ),
        _buildSkillCard(
          name: '🛡️ FOCUS',
          desc: 'Mindful concentration. Raised by Pomodoro sprints.',
          level: state.profile.skills['focus']!.level,
          xp: state.profile.skills['focus']!.xp,
          count: state.profile.skills['focus']!.count,
          requiredXp: state.getRequiredSkillXp(state.profile.skills['focus']!.level),
          color: const Color(0xFF8B5CF6),
        ),
        const SizedBox(height: 12),

        // Settings / Registry
        const Text(
          'CHARACTER REGISTRY SETTINGS',
          style: TextStyle(fontFamily: 'Orbitron', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white70),
        ),
        const SizedBox(height: 10),
        
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF111625),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero Name
              const Text('Hero Name', style: TextStyle(fontSize: 10, color: Colors.white54)),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _nameController,
                      style: const TextStyle(fontSize: 12, color: Colors.white),
                      decoration: InputDecoration(
                        fillColor: const Color(0xFF0A0E17),
                        filled: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    onPressed: () {
                      final n = _nameController.text.trim();
                      if (n.isNotEmpty) {
                        state.updateCharacterDetails(n, state.profile.charClass);
                      }
                    },
                    child: const Text('Save', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Class Change Select
              const Text('Character Class', style: TextStyle(fontSize: 10, color: Colors.white54)),
              const SizedBox(height: 4),
              DropdownButtonFormField<String>(
                value: state.profile.charClass,
                dropdownColor: const Color(0xFF111625),
                decoration: InputDecoration(
                  fillColor: const Color(0xFF0A0E17),
                  filled: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                ),
                style: const TextStyle(fontSize: 12, color: Colors.white),
                items: const [
                  DropdownMenuItem(value: 'none', child: Text('None (Novice)')),
                  DropdownMenuItem(value: 'chronomancer', child: Text('Chronomancer (🔮 Structure)')),
                  DropdownMenuItem(value: 'focus_knight', child: Text('Focus Knight (🛡️ Focus)')),
                  DropdownMenuItem(value: 'discipline_rogue', child: Text('Discipline Rogue (⚡ Discipline)')),
                ],
                onChanged: (val) {
                  if (val != null) {
                    state.updateCharacterDetails(state.profile.name, val);
                  }
                },
              ),
              const SizedBox(height: 12),

              // Volume Slider
              Row(
                children: [
                  const Text('Volume', style: TextStyle(fontSize: 10, color: Colors.white54)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Slider(
                      value: state.profile.audioVolume,
                      activeColor: themeColor,
                      onChanged: (val) {
                        state.updateAudioVolume(val);
                      },
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      state.toggleMute(!state.profile.isMuted);
                    },
                    child: Text(
                      state.profile.isMuted ? '🔇' : '🔊',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        
        // Prestige panel
        if (state.profile.level >= 25) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFEC4899), Color(0x22EC4899)]),
              border: Border.all(color: const Color(0xFFEC4899)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                const Text(
                  'ASCENSION PRESTIGE READY!',
                  style: TextStyle(fontFamily: 'Orbitron', fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Reset Level and stats to level 1 for a permanent +5% XP multiplier stacking bonus.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 9, color: Colors.white70),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEC4899),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Ascend to Prestige?'),
                        content: const Text('This will reset your main Level and sub-skills back to 1. In exchange, you get a permanent +5% XP multiplier stacking bonus. Proceed?'),
                        actions: [
                          TextButton(
                            child: const Text('Cancel'),
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                          TextButton(
                            child: const Text('Ascend!'),
                            onPressed: () {
                              Navigator.of(context).pop();
                              state.triggerPrestige();
                            },
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text(
                    'DOUBLE-TAP TO ASCEND 💎',
                    style: TextStyle(fontFamily: 'Orbitron', fontSize: 10, fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );

    // Shop, scrolls inventory, and achievements Panel content
    final shopPane = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'CHRONO GOLD MERCHANT',
          style: TextStyle(fontFamily: 'Orbitron', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white70),
        ),
        const SizedBox(height: 12),
        
        // Elixir Card
        _buildShopItemCard(
          title: 'Elixir of XP Boost',
          desc: 'Chemistry complete! +50% XP boost active for 30 minutes.',
          cost: 50,
          icon: '🧪',
          gold: state.profile.gold,
          onBuy: () {
            state.purchaseItem('elixir', 50);
          },
        ),
        // Shield Card
        _buildShopItemCard(
          title: 'Chrono Shield',
          desc: 'Protects daily streak from resetting on quest board fail.',
          cost: 100,
          icon: '🛡️',
          gold: state.profile.gold,
          onBuy: () {
            state.purchaseItem('shield', 100);
          },
        ),
        // Scroll Card
        _buildShopItemCard(
          title: 'Reward Scroll',
          desc: 'Write custom reward redeemable in your inventory block.',
          cost: 30,
          icon: '📜',
          gold: state.profile.gold,
          onBuy: () {
            _showScrollDialog(context, state);
          },
        ),
        
        // Custom scrolls inventory
        if (state.profile.customRewards.isNotEmpty) ...[
          const SizedBox(height: 12),
          const Text(
            'INSCRIBED SCROLL INVENTORY',
            style: TextStyle(fontFamily: 'Orbitron', fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFFFBBF24)),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF111625),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white10),
            ),
            child: ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.profile.customRewards.length,
              itemBuilder: (context, index) {
                final r = state.profile.customRewards[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0E17),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '📜 $r',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFBBF24).withOpacity(0.15),
                          foregroundColor: const Color(0xFFFBBF24),
                          side: const BorderSide(color: Color(0x33FBBF24)),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                        ),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Redeem Scroll?'),
                              content: Text('Claim your scroll reward: "$r"? This consumes the scroll.'),
                              actions: [
                                TextButton(
                                  child: const Text('No'),
                                  onPressed: () => Navigator.of(context).pop(),
                                ),
                                TextButton(
                                  child: const Text('Redeem'),
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                    state.redeemScroll(index);
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                        child: const Text('Redeem', style: TextStyle(fontFamily: 'Orbitron', fontSize: 9, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],

        const SizedBox(height: 16),

        // Achievements Grid
        const Text(
          'RPG CHARACTER MILESTONES',
          style: TextStyle(fontFamily: 'Orbitron', fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white70),
        ),
        const SizedBox(height: 10),
        
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.0,
          ),
          itemCount: ACHIEVEMENTS_DEF.length,
          itemBuilder: (context, index) {
            final ach = ACHIEVEMENTS_DEF[index];
            final isUnlocked = state.achievements.contains(ach['id']);
            
            return Tooltip(
              message: ach['desc']!,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF111625),
                  border: Border.all(
                    color: isUnlocked ? const Color(0xFFEAB308).withOpacity(0.4) : Colors.white10,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isUnlocked
                      ? [BoxShadow(color: const Color(0xFFEAB308).withOpacity(0.08), blurRadius: 8)]
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      ach['icon']!,
                      style: TextStyle(
                        fontSize: 24,
                        color: isUnlocked ? null : Colors.white24,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ach['title']!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'Orbitron',
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        color: isUnlocked ? Colors.white : Colors.white24,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 16),

        // -------------------------------------------------------------
        // DEVELOPER DEBUG SUITE DRAW DECK
        // -------------------------------------------------------------
        ExpansionTile(
          title: const Text(
            'DEVELOPER TESTING SUITE',
            style: TextStyle(fontFamily: 'Orbitron', fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white54),
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.black26,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildDebugBtn('Level Up', () {
                        state.profile.level++;
                        state.audio.playLevelUp();
                        state.onShowLevelUpCelebration?.call(state.profile.level);
                        state.saveState();
                        state.debugUpdate();
                      }),
                      _buildDebugBtn('Add 250 XP', () {
                        state.gainXPAndGold(250, 0);
                      }),
                      _buildDebugBtn('Add 150 Gold', () {
                        state.profile.gold += 150;
                        state.saveState();
                        state.debugUpdate();
                      }),
                      _buildDebugBtn('Day success', () {
                        // Injects a mock task yesterday that was completed to secure streak
                        final yesterday = DateTime.now().subtract(const Duration(days: 1));
                        final dateStr = '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
                        
                        state.profile.lastActiveDate = dateStr;
                        state.tasks.add(Task(
                          id: 'debug_${DateTime.now().millisecondsSinceEpoch}',
                          title: 'Debug complete quest',
                          priority: 'medium',
                          completed: true,
                          createdDate: dateStr,
                          completedDate: dateStr,
                        ));
                        state.saveState();
                        state.checkDayTransition();
                      }),
                      _buildDebugBtn('Day fail', () {
                        // Injects mock task yesterday that was NOT completed to fail streak
                        final yesterday = DateTime.now().subtract(const Duration(days: 1));
                        final dateStr = '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';
                        
                        state.profile.lastActiveDate = dateStr;
                        state.tasks.add(Task(
                          id: 'debug_${DateTime.now().millisecondsSinceEpoch}',
                          title: 'Debug incomplete quest',
                          priority: 'medium',
                          completed: false,
                          createdDate: dateStr,
                        ));
                        state.saveState();
                        state.checkDayTransition();
                      }),
                      _buildDebugBtn('Incept Blocks', () {
                        // Injects mock recurring schedule blocks
                        state.schedule.add(ScheduleBlock(
                          id: 'debug_block_weekdays',
                          title: '🛡️ Weekdays Focus Ritual',
                          startTime: '09:00',
                          endTime: '10:30',
                          repeatType: 'weekdays',
                          date: '',
                          repeatDays: [],
                        ));
                        state.schedule.add(ScheduleBlock(
                          id: 'debug_block_weekend',
                          title: '☕ Weekend Tavern Rest',
                          startTime: '11:00',
                          endTime: '12:30',
                          repeatType: 'custom',
                          date: '',
                          repeatDays: [0, 6], // Sat & Sun
                        ));
                        state.saveState();
                        state.debugUpdate();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Injected weekdays (9am) & Sat/Sun (11am) blocks.')),
                        );
                      }),
                      _buildDebugBtn('Unlock badges', () {
                        state.checkAchievement('first_task');
                        state.checkAchievement('first_block');
                        state.checkAchievement('first_focus');
                        state.checkAchievement('level_10');
                        state.checkAchievement('streak_7');
                        state.checkAchievement('tasks_50');
                        state.checkAchievement('focus_20');
                        state.checkAchievement('prestige_1');
                      }),
                      _buildDebugBtn('WIPE DATA', () {
                        state.resetAllData();
                      }, isDanger: true),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // View title
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Attributes & Perks',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Review RPG progression stats, shop for boosters, and toggle debug tools.',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Scrollable view columns
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 12, child: attributesPane),
                          const SizedBox(width: 16),
                          Expanded(flex: 14, child: shopPane),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          attributesPane,
                          const SizedBox(height: 20),
                          shopPane,
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShopItemCard({
    required String title,
    required String desc,
    required int cost,
    required String icon,
    required int gold,
    required VoidCallback onBuy,
  }) {
    final canAfford = gold >= cost;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFF111625),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black26,
              border: Border.all(color: Colors.white10),
            ),
            child: Center(
              child: Text(icon, style: const TextStyle(fontSize: 18)),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                const SizedBox(height: 2),
                Text(desc, style: const TextStyle(color: Colors.white54, fontSize: 9)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: canAfford ? const Color(0xFFFBBF24) : const Color(0xFF2E384E),
              foregroundColor: canAfford ? Colors.black : Colors.white24,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            ),
            onPressed: canAfford ? onBuy : null,
            child: Text(
              '🪙 $cost',
              style: const TextStyle(fontFamily: 'Orbitron', fontSize: 10, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDebugBtn(String label, VoidCallback onTap, {bool isDanger = false}) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: isDanger ? const Color(0xFFEF4444) : const Color(0xFF2E384E),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      onPressed: onTap,
      child: Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
    );
  }
}
