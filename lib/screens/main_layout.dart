import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import 'today_timeline.dart';
import 'tasks_journal.dart';
import 'reminders.dart';
import 'focus_timer.dart';
import 'stats_rpg.dart';
import '../widgets/class_selection.dart';
import '../widgets/level_up_celebration.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentTabIndex = 0;
  bool _initialized = false;
  bool _classSelectionShown = false;

  final List<Widget> _views = [
    const TodayTimelineScreen(),
    const TasksJournalScreen(),
    const RemindersScreen(),
    const FocusTimerScreen(),
    const StatsRpgScreen(),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final state = Provider.of<AppState>(context, listen: false);
      
      // Bind Toast Alerts Callback
      state.onShowToast = (title, desc, type) {
        if (!mounted) return;
        _showAppToast(title, desc, type);
      };

      // Bind Level Up Celebration Callback
      state.onShowLevelUpCelebration = (level) {
        if (!mounted) return;
        showDialog(
          context: context,
          barrierDismissible: true,
          builder: (context) => LevelUpCelebration(level: level),
        );
      };

      _initialized = true;
    }
  }

  void _showAppToast(String title, String desc, String type) {
    Color borderLeftColor = const Color(0xFF10B981);
    IconData icon = Icons.notifications;

    if (type == 'success') {
      borderLeftColor = const Color(0xFF10B981);
      icon = Icons.check_circle;
    } else if (type == 'warning') {
      borderLeftColor = const Color(0xFFEF4444);
      icon = Icons.warning;
    } else if (type == 'achievement') {
      borderLeftColor = const Color(0xFFEAB308);
      icon = Icons.emoji_events;
    } else if (type == 'info') {
      borderLeftColor = const Color(0xFF06B6D4);
      icon = Icons.info;
    }

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF111625),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Colors.white10),
        ),
        margin: const EdgeInsets.all(16),
        duration: const Duration(milliseconds: 3500),
        content: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: borderLeftColor, width: 4)),
          ),
          padding: const EdgeInsets.only(left: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(icon, color: borderLeftColor, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Orbitron',
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: type == 'achievement' ? const Color(0xFFEAB308) : Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                desc,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getClassThemeColor(String charClass) {
    if (charClass == 'chronomancer') return const Color(0xFF06B6D4);
    if (charClass == 'focus_knight') return const Color(0xFF8B5CF6);
    if (charClass == 'discipline_rogue') return const Color(0xFFF59E0B);
    return const Color(0xFF10B981); // Emerald XP default
  }

  @override
  Widget build(BuildContext context) {
    final state = Provider.of<AppState>(context);

    if (!state.isLoaded) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F172A),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF10B981),
          ),
        ),
      );
    }

    if (state.profile.charClass == 'none') {
      if (!_classSelectionShown) {
        _classSelectionShown = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => const ClassSelectionDialog(),
          );
        });
      }
    } else {
      _classSelectionShown = false;
    }

    final themeColor = _getClassThemeColor(state.profile.charClass);
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 768;

    // Prestige tag rendering helper
    String prestigeStarsStr = '';
    if (state.profile.prestige > 0) {
      final int starsCount = state.profile.prestige.clamp(0, 5);
      for (int i = 0; i < starsCount; i++) {
        prestigeStarsStr += '★';
      }
      if (state.profile.prestige > 5) prestigeStarsStr += '+';
    }

    // Active XP Elixir Check
    final isElixirActive = state.profile.activeElixirUntil > DateTime.now().millisecondsSinceEpoch;

    final isMobileHeader = screenWidth < 500;

    final levelBadgeRing = Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: themeColor, width: 2),
            boxShadow: [
              BoxShadow(
                color: themeColor.withOpacity(0.3),
                blurRadius: 8,
                spreadRadius: 1,
              )
            ],
          ),
        ),
        Text(
          '${state.profile.level}',
          style: const TextStyle(
            fontFamily: 'Orbitron',
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );

    final characterDetails = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              state.profile.name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.white,
              ),
            ),
            if (state.profile.charClass != 'none')
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                decoration: BoxDecoration(
                  color: themeColor.withOpacity(0.15),
                  border: Border.all(color: themeColor.withOpacity(0.4)),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  state.profile.charClass.toUpperCase().replaceAll('_', ' '),
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: themeColor,
                  ),
                ),
              ),
            if (state.profile.prestige > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFEC4899), Color(0x33EC4899)],
                  ),
                  border: Border.all(color: const Color(0xFFEC4899)),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'PRESTIGE ${state.profile.prestige} $prestigeStarsStr',
                  style: const TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ],
    );

    final rankTitleText = Text(
      state.getRankTitle(state.profile.level),
      style: const TextStyle(
        fontFamily: 'Orbitron',
        fontWeight: FontWeight.w600,
        fontSize: 10,
        color: Colors.white70,
      ),
    );

    final indicatorsWrap = Wrap(
      spacing: 6,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (isElixirActive)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF8B5CF6).withOpacity(0.15),
              border: Border.all(color: const Color(0xFF8B5CF6).withOpacity(0.4)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('🧪', style: TextStyle(fontSize: 10)),
                SizedBox(width: 2),
                Text(
                  'BOOSTED',
                  style: TextStyle(
                    fontFamily: 'Orbitron',
                    fontSize: 7,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFA78BFA),
                  ),
                ),
              ],
            ),
          ),
        if (state.profile.hasShield)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: const Color(0xFF06B6D4).withOpacity(0.15),
              border: Border.all(color: const Color(0xFF06B6D4).withOpacity(0.4)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text('🛡️', style: TextStyle(fontSize: 10)),
          ),
        // Gold Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFFBBF24).withOpacity(0.08),
            border: Border.all(color: const Color(0xFFFBBF24).withOpacity(0.25)),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🪙', style: TextStyle(fontSize: 12)),
              const SizedBox(width: 3),
              Text(
                '${state.profile.gold}g',
                style: const TextStyle(
                  fontFamily: 'Orbitron',
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                  color: Color(0xFFFBBF24),
                ),
              ),
            ],
          ),
        ),
        // Streak Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          decoration: BoxDecoration(
            color: const Color(0xFFEF4444).withOpacity(0.08),
            border: Border.all(color: const Color(0xFFEF4444).withOpacity(0.25)),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🔥', style: TextStyle(fontSize: 12)),
              const SizedBox(width: 3),
              Text(
                '${state.profile.streakDays}d',
                style: const TextStyle(
                  fontFamily: 'Orbitron',
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                  color: Color(0xFFEF4444),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    return Theme(
      data: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0E17),
        colorScheme: ColorScheme.fromSeed(
          seedColor: themeColor,
          brightness: Brightness.dark,
        ),
      ),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
            // -------------------------------------------------------------
            // PERSISTENT RPG HEADER
            // -------------------------------------------------------------
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              decoration: const BoxDecoration(
                color: Color(0xFF0A0E17),
                border: Border(bottom: BorderSide(color: Colors.white10)),
              ),
              child: Column(
                children: [
                  if (isMobileHeader) ...[
                    Row(
                      children: [
                        levelBadgeRing,
                        const SizedBox(width: 12),
                        Expanded(child: characterDetails),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        rankTitleText,
                        indicatorsWrap,
                      ],
                    ),
                  ] else ...[
                    Row(
                      children: [
                        levelBadgeRing,
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              characterDetails,
                              const SizedBox(height: 2),
                              rankTitleText,
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        indicatorsWrap,
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  
                  // XP Progress Bar
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: SizedBox(
                            height: 6,
                            child: LinearProgressIndicator(
                              value: state.profile.xp / state.getRequiredXp(state.profile.level),
                              backgroundColor: Colors.white.withOpacity(0.05),
                              color: themeColor,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${state.profile.xp} / ${state.getRequiredXp(state.profile.level)} XP',
                        style: const TextStyle(
                          fontFamily: 'Orbitron',
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // -------------------------------------------------------------
            // WORKSPACE: Content Area + Navigation
            // -------------------------------------------------------------
            Expanded(
              child: Row(
                children: [
                  // Sidebar Navigation (for Desktop sizes)
                  if (isDesktop)
                    NavigationRail(
                      selectedIndex: _currentTabIndex,
                      backgroundColor: const Color(0xFF111625),
                      onDestinationSelected: (index) {
                        setState(() {
                          _currentTabIndex = index;
                        });
                      },
                      labelType: NavigationRailLabelType.all,
                      selectedLabelTextStyle: TextStyle(color: themeColor, fontSize: 11, fontWeight: FontWeight.bold),
                      unselectedLabelTextStyle: const TextStyle(color: Colors.white54, fontSize: 11),
                      selectedIconTheme: IconThemeData(color: themeColor),
                      unselectedIconTheme: const IconThemeData(color: Colors.white54),
                      destinations: const [
                        NavigationRailDestination(
                          icon: Icon(Icons.calendar_today_outlined),
                          selectedIcon: Icon(Icons.calendar_today),
                          label: Text('Today'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.assignment_outlined),
                          selectedIcon: Icon(Icons.assignment_turned_in),
                          label: Text('Quests'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.notifications_active_outlined),
                          selectedIcon: Icon(Icons.notifications_active),
                          label: Text('Alerts'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.hourglass_empty_outlined),
                          selectedIcon: Icon(Icons.hourglass_full),
                          label: Text('Focus'),
                        ),
                        NavigationRailDestination(
                          icon: Icon(Icons.bar_chart_outlined),
                          selectedIcon: Icon(Icons.bar_chart),
                          label: Text('Stats'),
                        ),
                      ],
                    ),
                  
                  // Main view screen
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      switchInCurve: Curves.easeInOut,
                      switchOutCurve: Curves.easeInOut,
                      child: KeyedSubtree(
                        key: ValueKey<int>(_currentTabIndex),
                        child: _views[_currentTabIndex],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
        
        // Bottom Navigation (for Mobile sizes)
        bottomNavigationBar: isDesktop
            ? null
            : NavigationBar(
                selectedIndex: _currentTabIndex,
                backgroundColor: const Color(0xFF111625),
                indicatorColor: themeColor.withOpacity(0.2),
                onDestinationSelected: (index) {
                  setState(() {
                    _currentTabIndex = index;
                  });
                },
                destinations: [
                  NavigationDestination(
                    icon: const Icon(Icons.calendar_today_outlined),
                    selectedIcon: Icon(Icons.calendar_today, color: themeColor),
                    label: 'Today',
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.assignment_outlined),
                    selectedIcon: Icon(Icons.assignment_turned_in, color: themeColor),
                    label: 'Quests',
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.notifications_active_outlined),
                    selectedIcon: Icon(Icons.notifications_active, color: themeColor),
                    label: 'Alerts',
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.hourglass_empty_outlined),
                    selectedIcon: Icon(Icons.hourglass_full, color: themeColor),
                    label: 'Focus',
                  ),
                  NavigationDestination(
                    icon: const Icon(Icons.bar_chart_outlined),
                    selectedIcon: Icon(Icons.bar_chart, color: themeColor),
                    label: 'Stats',
                  ),
                ],
              ),
      ),
    );
  }
}
