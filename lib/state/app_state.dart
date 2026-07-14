import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/profile.dart';
import '../models/task.dart';
import '../models/schedule_block.dart';
import '../models/reminder.dart';
import '../services/persistence.dart';
import '../services/audio.dart';

const List<Map<String, String>> ACHIEVEMENTS_DEF = [
  { 'id': 'first_task', 'title': "First Quest", 'desc': "Completed your first daily quest", 'icon': "🎯" },
  { 'id': 'first_block', 'title': "Time Architect", 'desc': "Completed your first scheduled time block", 'icon': "🧱" },
  { 'id': 'first_focus', 'title': "Deep Thinker", 'desc': "Completed your first focus timer session", 'icon': "⏳" },
  { 'id': 'level_10', 'title': "Chunin Promotion", 'desc': "Reached Character Level 10", 'icon': "🌟" },
  { 'id': 'streak_7', 'title': "Steady Rhythm", 'desc': "Maintained a 7-day productivity streak", 'icon': "🔥" },
  { 'id': 'tasks_50', 'title': "Legendary Hero", 'desc': "Completed 50 quests in total", 'icon': "👑" },
  { 'id': 'focus_20', 'title': "Master of Focus", 'desc': "Completed 20 focus timer sessions", 'icon': "☯" },
  { 'id': 'prestige_1', 'title': "Ascended Being", 'desc': "Triggered your first prestige reset", 'icon': "💎" }
];

class AppState extends ChangeNotifier {
  final PersistenceService _persistence = PersistenceService();
  final AudioService audio = AudioService();

  // App State variables
  late Profile profile;
  List<Task> tasks = [];
  List<ScheduleBlock> schedule = [];
  List<Reminder> reminders = [];
  List<String> achievements = [];

  // Focus Timer properties
  String timerMode = 'focus'; // 'focus' | 'short-break' | 'long-break'
  String timerState = 'idle'; // 'idle' | 'running' | 'paused'
  int timeRemaining = 25 * 60;
  int totalSessionDuration = 25 * 60;
  Timer? _countdownTimer;

  // Reminders checker timer
  Timer? _remindersDaemon;
  
  // Date transition timer
  Timer? _dateChecker;

  // Callback to display toasts from UI screens
  void Function(String title, String desc, String type)? onShowToast;

  bool _isLoaded = false;
  bool get isLoaded => _isLoaded;

  AppState() {
    _initializeDefaultState();
    loadState();
  }

  void _initializeDefaultState() {
    profile = Profile(
      xp: 0,
      level: 1,
      prestige: 0,
      skills: {
        'discipline': Skill(xp: 0, level: 1, count: 0),
        'structure': Skill(xp: 0, level: 1, count: 0),
        'focus': Skill(xp: 0, level: 1, count: 0),
      },
      streakDays: 0,
      lastActiveDate: _getLocalDateString(),
      name: 'Hero',
      charClass: 'none',
      gold: 0,
      audioVolume: 0.5,
      isMuted: false,
      activeElixirUntil: 0,
      hasShield: false,
      customRewards: [],
    );
    tasks = [];
    schedule = [];
    reminders = [];
    achievements = [];
  }

  // =============================================================
  // PERSISTENCE INTERFACE
  // =============================================================

  Future<void> loadState() async {
    try {
      final stateJson = await _persistence.loadState();
      if (stateJson != null) {
        try {
          final profileRaw = stateJson['profile'] as Map<String, dynamic>;
          profile = Profile.fromJson(profileRaw);
          
          final tasksRaw = stateJson['tasks'] as List? ?? [];
          tasks = tasksRaw.map((t) => Task.fromJson(t as Map<String, dynamic>)).toList();
          
          final scheduleRaw = stateJson['schedule'] as List? ?? [];
          schedule = scheduleRaw.map((s) => ScheduleBlock.fromJson(s as Map<String, dynamic>)).toList();
          
          final remindersRaw = stateJson['reminders'] as List? ?? [];
          reminders = remindersRaw.map((r) => Reminder.fromJson(r as Map<String, dynamic>)).toList();
          
          achievements = List<String>.from(stateJson['achievements'] as List? ?? []);
        } catch (e) {
          print('Error parsing loaded state: $e');
          _initializeDefaultState();
        }
      }
    } catch (e) {
      print('Error loading state: $e');
    } finally {
      // Attune audio settings
      audio.updateSettings(isMuted: profile.isMuted, volume: profile.audioVolume);

      // Run startup systems checks
      checkDayTransition();
      _startRemindersDaemon();
      _startDateCheckerDaemon();

      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> saveState() async {
    final Map<String, dynamic> stateJson = {
      'profile': profile.toJson(),
      'tasks': tasks.map((t) => t.toJson()).toList(),
      'schedule': schedule.map((s) => s.toJson()).toList(),
      'reminders': reminders.map((r) => r.toJson()).toList(),
      'achievements': achievements,
    };
    await _persistence.saveState(stateJson);
  }

  Future<void> resetAllData() async {
    _stopTimer();
    _remindersDaemon?.cancel();
    _dateChecker?.cancel();
    await _persistence.clearAllData();
    _initializeDefaultState();
    _startRemindersDaemon();
    _startDateCheckerDaemon();
    notifyListeners();
  }

  // =============================================================
  // RPG MATH SYSTEM
  // =============================================================

  int getRequiredXp(int lvl) => lvl * 100;
  int getRequiredSkillXp(int lvl) => lvl * 50;

  String getRankTitle(int lvl) {
    const ranksDef = [
      {'lv': 1, 'title': 'Academy Student'},
      {'lv': 5, 'title': 'Genin'},
      {'lv': 10, 'title': 'Chunin'},
      {'lv': 15, 'title': 'Tokubetsu Jonin'},
      {'lv': 20, 'title': 'Jonin'},
      {'lv': 25, 'title': 'Kage / Hokage'},
    ];
    String title = ranksDef[0]['title'] as String;
    for (final r in ranksDef) {
      if (lvl >= (r['lv'] as int)) {
        title = r['title'] as String;
      }
    }
    return title;
  }

  // Returns actual XP and Gold added
  Map<String, int> gainXPAndGold(int baseXp, int baseGold, {String? skillTrackName}) {
    double xpMult = 1.0;
    
    // Prestige bonus (+5% per prestige)
    xpMult += 0.05 * profile.prestige;
    
    // Elixir boost (+50%)
    if (profile.activeElixirUntil > DateTime.now().millisecondsSinceEpoch) {
      xpMult += 0.5;
    }
    
    // Class bonus (+10% on matching sub-track)
    if (skillTrackName != null && profile.charClass != 'none') {
      if (profile.charClass == 'chronomancer' && skillTrackName == 'structure') xpMult += 0.1;
      if (profile.charClass == 'focus_knight' && skillTrackName == 'focus') xpMult += 0.1;
      if (profile.charClass == 'discipline_rogue' && skillTrackName == 'discipline') xpMult += 0.1;
    }

    final int actualXp = (baseXp * xpMult).round();
    final int actualGold = baseGold; // Flat gold

    profile.xp += actualXp;
    profile.gold += actualGold;

    // Award sub-skill XP
    if (skillTrackName != null && profile.skills.containsKey(skillTrackName)) {
      final sk = profile.skills[skillTrackName]!;
      sk.xp += actualXp;
      while (sk.xp >= getRequiredSkillXp(sk.level)) {
        sk.xp -= getRequiredSkillXp(sk.level);
        sk.level++;
        _triggerToast('${skillTrackName.toUpperCase()} Level Up!', 'Your sub-stat $skillTrackName rose to level ${sk.level}!', 'info');
      }
    }

    // Check main level up
    bool leveledUp = false;
    while (profile.xp >= getRequiredXp(profile.level)) {
      profile.xp -= getRequiredXp(profile.level);
      profile.level++;
      leveledUp = true;
    }

    if (leveledUp) {
      audio.playLevelUp();
      checkAchievement('level_10');
      // Trigger celebrate dialog
      Future.delayed(const Duration(milliseconds: 300), () {
        _triggerLevelUpCelebration(profile.level);
      });
    }

    saveState();
    notifyListeners();
    return {'xp': actualXp, 'gold': actualGold};
  }

  void refundXPAndGold(int xpAwarded, int goldAwarded, {String? skillTrackName}) {
    profile.xp = (profile.xp - xpAwarded).clamp(0, double.infinity).toInt();
    profile.gold = (profile.gold - goldAwarded).clamp(0, double.infinity).toInt();

    if (skillTrackName != null && profile.skills.containsKey(skillTrackName)) {
      final sk = profile.skills[skillTrackName]!;
      sk.xp -= xpAwarded;
      while (sk.xp < 0 && sk.level > 1) {
        sk.level--;
        sk.xp += getRequiredSkillXp(sk.level);
      }
      sk.xp = sk.xp.clamp(0, double.infinity).toInt();
    }

    while (profile.xp < 0 && profile.level > 1) {
      profile.level--;
      profile.xp += getRequiredXp(profile.level);
    }
    profile.xp = profile.xp.clamp(0, double.infinity).toInt();

    saveState();
    notifyListeners();
  }

  void checkAchievement(String id) {
    if (achievements.contains(id)) return;
    achievements.add(id);
    
    final achDef = ACHIEVEMENTS_DEF.firstWhere((a) => a['id'] == id);
    audio.playAchievement();
    _triggerToast('Achievement Unlocked!', '🏆 ${achDef['title']} — ${achDef['desc']}', 'achievement');
    
    saveState();
    notifyListeners();
  }

  void triggerPrestige() {
    if (profile.level < 25) return;
    audio.playPrestige();

    profile.prestige++;
    profile.level = 1;
    profile.xp = 0;

    profile.skills.forEach((k, v) {
      v.level = 1;
      v.xp = 0;
    });

    checkAchievement('prestige_1');
    _triggerToast('Prestige Ascension!', 'Transcended to prestige ${profile.prestige}! +${profile.prestige * 5}% XP stacking multiplier.', 'success');
    
    saveState();
    notifyListeners();
  }

  // =============================================================
  // QUEST JOURNAL (TASKS) CONTROLLER
  // =============================================================

  void addTask(String title, String priority, bool repeatDaily) {
    final task = Task(
      id: 'task_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      priority: priority,
      repeatDaily: repeatDaily,
      createdDate: _getLocalDateString(),
    );
    tasks.add(task);
    saveState();
    _triggerToast('Quest Accepted', '"$title" added to quest log!', 'info');
    notifyListeners();
  }

  void toggleTaskComplete(Task task, bool completed) {
    task.completed = completed;
    if (completed) {
      audio.playTaskCheck();
      task.completedDate = _getLocalDateString();
      
      int xpBase = 10;
      int goldBase = 5;
      if (task.priority == 'medium') { xpBase = 15; goldBase = 10; }
      else if (task.priority == 'high') { xpBase = 25; goldBase = 20; }

      final results = gainXPAndGold(xpBase, goldBase, skillTrackName: 'discipline');
      task.xpAwarded = results['xp']!;
      task.goldAwarded = results['gold']!;
      profile.skills['discipline']!.count++;

      _triggerToast('Quest Cleared!', '"${task.title}" completed! +${task.xpAwarded} XP, +${task.goldAwarded}g', 'success');
      
      checkAchievement('first_task');
      if (profile.skills['discipline']!.count >= 50) {
        checkAchievement('tasks_50');
      }

      // Check daily board clear
      final todayActive = tasks.where((t) => !t.completed).toList();
      if (tasks.isNotEmpty && todayActive.isEmpty) {
        _triggerToast('Quest Board Cleared! 🔥', 'Your streak is secured for tomorrow.', 'success');
      }
    } else {
      refundXPAndGold(task.xpAwarded, task.goldAwarded, skillTrackName: 'discipline');
      task.xpAwarded = 0;
      task.goldAwarded = 0;
      task.completedDate = null;
      profile.skills['discipline']!.count = (profile.skills['discipline']!.count - 1).clamp(0, double.infinity).toInt();
    }
    saveState();
    notifyListeners();
  }

  void deleteTask(Task task) {
    if (task.completed) {
      refundXPAndGold(task.xpAwarded, task.goldAwarded, skillTrackName: 'discipline');
      profile.skills['discipline']!.count = (profile.skills['discipline']!.count - 1).clamp(0, double.infinity).toInt();
    }
    tasks.removeWhere((t) => t.id == task.id);
    saveState();
    _triggerToast('Quest Abandoned', 'Quest "${task.title}" deleted.', 'warning');
    notifyListeners();
  }

  // =============================================================
  // TODAY TIMELINE CONTROLLER
  // =============================================================

  void addScheduleBlock(String title, String start, String end, String repeatType, String date, List<int> repeatDays) {
    final block = ScheduleBlock(
      id: 'block_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      startTime: start,
      endTime: end,
      repeatType: repeatType,
      date: date,
      repeatDays: repeatDays,
    );
    schedule.add(block);
    saveState();
    _triggerToast('Time Block Scheduled', '"$title" locked to timeline.', 'info');
    notifyListeners();
  }

  void toggleBlockComplete(ScheduleBlock block, bool completed, {String? dateStr}) {
    final targetDateStr = dateStr ?? _getLocalDateString();
    
    if (block.repeatType == 'single') {
      block.completed = completed;
      if (completed) {
        audio.playBlockCheck();
        final results = gainXPAndGold(10, 5, skillTrackName: 'structure');
        block.xpAwarded = results['xp']!;
        block.goldAwarded = results['gold']!;
        profile.skills['structure']!.count++;
        _triggerToast('Structure Completed', 'Schedule block finished! +${block.xpAwarded} XP, +${block.goldAwarded}g', 'info');
        checkAchievement('first_block');
      } else {
        refundXPAndGold(block.xpAwarded, block.goldAwarded, skillTrackName: 'structure');
        block.xpAwarded = 0;
        block.goldAwarded = 0;
        profile.skills['structure']!.count = (profile.skills['structure']!.count - 1).clamp(0, double.infinity).toInt();
      }
    } else {
      // Recurring block completion dates
      if (completed) {
        audio.playBlockCheck();
        final results = gainXPAndGold(10, 5, skillTrackName: 'structure');
        block.completedDates[targetDateStr] = {
          'xpAwarded': results['xp']!,
          'goldAwarded': results['gold']!,
        };
        profile.skills['structure']!.count++;
        _triggerToast('Structure Completed', 'Schedule block finished! +${results['xp']} XP, +${results['gold']}g', 'info');
        checkAchievement('first_block');
      } else {
        final log = block.completedDates[targetDateStr];
        if (log != null) {
          refundXPAndGold(log['xpAwarded'] ?? 10, log['goldAwarded'] ?? 5, skillTrackName: 'structure');
        }
        block.completedDates.remove(targetDateStr);
        profile.skills['structure']!.count = (profile.skills['structure']!.count - 1).clamp(0, double.infinity).toInt();
      }
    }
    saveState();
    notifyListeners();
  }

  void deleteScheduleBlock(ScheduleBlock block, {String? dateStr}) {
    final targetDateStr = dateStr ?? _getLocalDateString();
    if (block.repeatType == 'single') {
      if (block.completed) {
        refundXPAndGold(block.xpAwarded, block.goldAwarded, skillTrackName: 'structure');
        profile.skills['structure']!.count = (profile.skills['structure']!.count - 1).clamp(0, double.infinity).toInt();
      }
    } else {
      final log = block.completedDates[targetDateStr];
      if (log != null) {
        refundXPAndGold(log['xpAwarded'] ?? 10, log['goldAwarded'] ?? 5, skillTrackName: 'structure');
        profile.skills['structure']!.count = (profile.skills['structure']!.count - 1).clamp(0, double.infinity).toInt();
      }
    }
    schedule.removeWhere((s) => s.id == block.id);
    saveState();
    _triggerToast('Block Removed', '"${block.title}" deleted.', 'warning');
    notifyListeners();
  }

  // =============================================================
  // CHRONO ALERTS (REMINDERS) CONTROLLER
  // =============================================================

  void addReminder(String title, String dateTime) {
    final rem = Reminder(
      id: 'reminder_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      dateTime: dateTime,
    );
    reminders.add(rem);
    saveState();
    _triggerToast('Chrono Lock Set', 'Alert for "$title" scheduled.', 'info');
    notifyListeners();
  }

  void deleteReminder(Reminder rem) {
    reminders.removeWhere((r) => r.id == rem.id);
    saveState();
    notifyListeners();
  }

  void _startRemindersDaemon() {
    _remindersDaemon?.cancel();
    _remindersDaemon = Timer.periodic(const Duration(seconds: 10), (timer) {
      final now = DateTime.now();
      bool triggeredAny = false;

      for (final rem in reminders) {
        if (!rem.triggered) {
          final remTime = DateTime.tryParse(rem.dateTime);
          if (remTime != null && remTime.isBefore(now)) {
            rem.triggered = true;
            triggeredAny = true;
            
            audio.playTimerAlarm();
            _triggerToast('CHRONO ALERT ⏱', 'Time block reminder: "${rem.title}" is due!', 'warning');
          }
        }
      }

      if (triggeredAny) {
        saveState();
        notifyListeners();
      }
    });
  }

  // =============================================================
  // POMODORO FOCUS TIMER
  // =============================================================

  void setTimerMode(String mode) {
    if (timerState == 'running') {
      _stopTimer();
    }
    timerMode = mode;
    timerState = 'idle';
    
    if (mode == 'focus') {
      timeRemaining = 25 * 60;
    } else if (mode == 'short-break') {
      timeRemaining = 5 * 60;
    } else if (mode == 'long-break') {
      timeRemaining = 15 * 60;
    }
    totalSessionDuration = timeRemaining;
    notifyListeners();
  }

  void startPauseTimer() {
    if (timerState == 'idle' || timerState == 'paused') {
      timerState = 'running';
      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (timeRemaining > 0) {
          timeRemaining--;
          notifyListeners();
        } else {
          _handleTimerFinish();
        }
      });
    } else {
      timerState = 'paused';
      _countdownTimer?.cancel();
    }
    notifyListeners();
  }

  void resetTimer() {
    _stopTimer();
    timerState = 'idle';
    setTimerMode(timerMode);
  }

  void _stopTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  void _handleTimerFinish() {
    _stopTimer();
    timerState = 'idle';
    audio.playTimerAlarm();

    if (timerMode == 'focus') {
      profile.skills['focus']!.count++;
      
      // Log session in history
      final todayStr = _getLocalDateString();
      final sessionLog = {
        'date': todayStr,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'duration': (totalSessionDuration / 60).round(),
      };
      
      // We will store focus session logs in the history list inside AppState or profile?
      // Let's add it to profile/focus sessions history
      // We will trigger 20 XP and 15 Gold Focus reward!
      final results = gainXPAndGold(20, 15, skillTrackName: 'focus');
      _triggerToast('Focus Complete! ⏳', 'Completed Pomodoro session! +${results['xp']} XP, +${results['gold']}g', 'success');

      checkAchievement('first_focus');
      if (profile.skills['focus']!.count >= 20) {
        checkAchievement('focus_20');
      }

      setTimerMode('short-break');
    } else {
      _triggerToast('Break Over', 'Time to focus again!', 'info');
      setTimerMode('focus');
    }
    saveState();
    notifyListeners();
  }

  // =============================================================
  // MERCHANT GOLD SHOP & INVENTORY
  // =============================================================

  void purchaseItem(String item, int cost) {
    if (profile.gold < cost) {
      _triggerToast('Merchant: Insufficient Gold!', 'Complete more quests to earn gold.', 'warning');
      return;
    }

    profile.gold -= cost;

    if (item == 'elixir') {
      final currentEnd = profile.activeElixirUntil > DateTime.now().millisecondsSinceEpoch 
          ? profile.activeElixirUntil 
          : DateTime.now().millisecondsSinceEpoch;
      profile.activeElixirUntil = currentEnd + (30 * 60 * 1000);
      _triggerToast('Elixir Active', '+50% XP booster active for 30 minutes!', 'success');
    } else if (item == 'shield') {
      if (profile.hasShield) {
        profile.gold += cost; // refund
        _triggerToast('Merchant: Limit Reached', 'You already possess an active Chrono Shield!', 'warning');
        return;
      }
      profile.hasShield = true;
      _triggerToast('Shield Equipped', 'Your daily streak is protected once.', 'success');
    } else if (item == 'scroll') {
      // Handled in UI popup. We call `addScroll` from UI instead
    }

    saveState();
    notifyListeners();
  }

  void addCustomScroll(String text) {
    profile.customRewards.add(text);
    saveState();
    _triggerToast('Scroll Purchased', 'Inscribed reward scroll: "$text"', 'success');
    notifyListeners();
  }

  void redeemScroll(int index) {
    if (index >= 0 && index < profile.customRewards.length) {
      final reward = profile.customRewards[index];
      profile.customRewards.removeAt(index);
      saveState();
      _triggerToast('Scroll Redeemed!', 'Enjoy your reward: "$reward"', 'success');
      notifyListeners();
    }
  }

  // =============================================================
  // VOLUME & CLASS REGISTRATION SETTING HANDLERS
  // =============================================================

  void updateCharacterDetails(String name, String charClass) {
    profile.name = name;
    profile.charClass = charClass;
    saveState();
    _triggerToast('Adventure Setup!', 'Welcome, $name the ${charClass.toUpperCase()}!', 'success');
    notifyListeners();
  }

  void updateAudioVolume(double vol) {
    profile.audioVolume = vol;
    profile.isMuted = (vol == 0);
    audio.updateSettings(isMuted: profile.isMuted, volume: profile.audioVolume);
    saveState();
    notifyListeners();
  }

  void toggleMute(bool isMuted) {
    profile.isMuted = isMuted;
    if (!isMuted && profile.audioVolume == 0) {
      profile.audioVolume = 0.5;
    }
    audio.updateSettings(isMuted: profile.isMuted, volume: profile.audioVolume);
    saveState();
    notifyListeners();
  }

  // =============================================================
  // DAY TRANSITIONS SYSTEM
  // =============================================================

  void checkDayTransition() {
    final todayStr = _getLocalDateString();
    final lastDate = profile.lastActiveDate;

    if (lastDate.isNotEmpty && lastDate != todayStr) {
      // 1. Evaluate Daily Quest Streak
      final yesterdayTasks = tasks.where((t) => t.createdDate == lastDate).toList();
      final hasTasks = yesterdayTasks.isNotEmpty;
      final allCompleted = hasTasks && yesterdayTasks.every((t) => t.completed);

      if (allCompleted) {
        profile.streakDays++;
        final results = gainXPAndGold(50, 30);
        _triggerToast('STREAK UNBROKEN! 🔥', 'Completed yesterday\'s quests! +${results['xp']} XP, +${results['gold']}g Streak Bonus!', 'success');
        
        if (profile.streakDays >= 7) {
          checkAchievement('streak_7');
        }
      } else {
        if (hasTasks) {
          if (profile.hasShield) {
            profile.hasShield = false;
            _triggerToast('🛡️ Streak Shield Consumed!', 'Streak preserved successfully!', 'success');
          } else {
            profile.streakDays = 0;
            _triggerToast('Streak Lost', 'You had incomplete quests yesterday. Streak reset.', 'warning');
          }
        }
      }

      // 2. Reset Repeat Daily tasks
      for (final t in tasks) {
        if (t.repeatDaily) {
          t.completed = false;
          t.completedDate = null;
          t.xpAwarded = 0;
          t.goldAwarded = 0;
        }
      }

      // 3. Reset daily Pomodoro timers count
      // Clear logs count or log total today
      
      profile.lastActiveDate = todayStr;
      saveState();
      notifyListeners();
    } else if (lastDate.isEmpty) {
      profile.lastActiveDate = todayStr;
      saveState();
    }
  }

  void _startDateCheckerDaemon() {
    _dateChecker?.cancel();
    // Check for day change every 2 minutes
    _dateChecker = Timer.periodic(const Duration(minutes: 2), (timer) {
      checkDayTransition();
    });
  }

  void debugUpdate() {
    notifyListeners();
  }

  // =============================================================
  // SYSTEM HELPERS
  // =============================================================

  String _getLocalDateString() {
    final d = DateTime.now();
    final year = d.year;
    final month = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  void _triggerToast(String title, String desc, String type) {
    if (onShowToast != null) {
      onShowToast!(title, desc, type);
    }
  }

  // Helper bindings for dialog celebrations
  void Function(int level)? onShowLevelUpCelebration;
  void _triggerLevelUpCelebration(int level) {
    if (onShowLevelUpCelebration != null) {
      onShowLevelUpCelebration!(level);
    }
  }

  @override
  void dispose() {
    _stopTimer();
    _remindersDaemon?.cancel();
    _dateChecker?.cancel();
    super.dispose();
  }
}
