# 🔮 Flow — RPG Productivity Planner

[![Flutter Version](https://img.shields.io/badge/flutter-v3.12+-02569B?logo=flutter&style=flat-square)](https://flutter.dev)
[![Platform](https://img.shields.io/badge/platform-android%20%7C%20ios%20%7C%20windows-000000?style=flat-square)](#)
[![License](https://img.shields.io/badge/license-MIT-4CAF50?style=flat-square)](#)

**Flow** is a gamified RPG productivity and time-blocking application built with Flutter. It transforms your daily schedule, tasks, and concentration goals into an adventure quest log, rewarding you with Experience Points (XP) and Gold coins as you get things done. Build your character, unlock achievements, choose special classes, and purchase items from the merchant shop to boost your productivity.

---

## ⚔️ Core Systems & Features

### 1. 📅 Date-Aware Timeline
- **Hour-by-Hour Timeline**: Displays your schedule from `06:00` to `23:00` with visual layout columns handling overlapping blocks.
- **Dynamic Date Switcher**: Click the navigation arrows (`<` / `>`) or the underlined date to select any day (today, tomorrow, or upcoming calendar days).
- **Live Indicator**: A glowing red line displays your current time relative to the schedule (only shown on the current day).
- **Repeating Blocks**: Schedule single-day events, weekday-only tasks, or custom days of the week.

### 2. 📜 Quest Journal (Tasks)
- **Gamified Quests**: Add tasks with priority weights (`Low`, `Medium`, `High`) that dynamically scale the XP and Gold rewards upon completion.
- **Filters**: Quickly toggle views between `All`, `Active`, and `Completed` quests.
- **Streaks**: Completing all active daily quests secures your productivity streak for the next day. Failing quests risks breaking your streak!

### 3. ⏳ Hourglass Focus Timer
- **Pomodoro Modes**: Toggle between **Focus** (25 mins), **Short Break** (5 mins), and **Long Break** (15 mins).
- **Concentration Rewards**: Successfully finishing a focus session awards `+20 XP` and `+15 Gold` and counts towards focus milestones.

### 4. 🪙 Merchant Gold Shop
- **XP Elixir**: Boosts all incoming XP gains by `+50%` for 30 minutes.
- **Chrono Shield**: Equips a shield that automatically absorbs one streak break penalty if you have incomplete quests.
- **Reward Scrolls**: Buy custom scrolls where you can write down real-life rewards (e.g., "Watch an episode of anime") and redeem them using your in-game gold.

### 5. 🌟 RPG Leveling & Classes
- **Dynamic Classes**: Choose your path on first startup:
  - 🔮 **Chronomancer**: `+10%` XP bonus for completing scheduled Timeline blocks.
  - 🛡️ **Focus Knight**: `+10%` XP bonus for completing Pomodoro Focus sessions.
  - ⚡ **Discipline Rogue**: `+10%` XP bonus for clearing Quest Journal items.
- **Prestige Reset**: Reaching character level 25 allows you to trigger a **Prestige Ascension**, resetting your level but granting a permanent stacking `+5%` XP multiplier per prestige tier.
- **Milestone Achievements**: Unlock 8 unique trophies (e.g., Chunin Promotion, Time Architect, Master of Focus) as you progress.

---

## 🛠️ Tech Stack & Architecture

- **UI Framework**: [Flutter](https://flutter.dev) (Dart)
- **State Management**: [Provider](https://pub.dev/packages/provider) (ChangeNotifier architecture with decoupled view states)
- **Persistence**: [SharedPreferences](https://pub.dev/packages/shared_preferences) (Encodes and decodes JSON profiles, schedules, tasks, and reminders to local storage)
- **Audio Effects**: Local asset synthesizer playing feedback sound effects for level-ups, quest completions, and timer alarms.

---

## 🌎 Getting Started

### Prerequisites
Make sure you have [Flutter SDK](https://docs.flutter.dev/get-started/install) installed on your system.

### Running the App
1. Clone or navigate to the repository directory:
   ```bash
   cd daybook_flutter
   ```
2. Fetch package dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application in debug mode:
   ```bash
   flutter run
   ```

### Customizing App Branding
The app utilizes automated build tools for name and icon customization.

#### 1. Changing the App Launcher Icons
If you modify the logo image asset at `assets/images/flow_logo.png`, regenerate the Android mipmap configurations by running:
```bash
flutter pub run flutter_launcher_icons
```

#### 2. Compiling a Release APK
Build optimized, split architecture APKs for Android installation:
```bash
flutter build apk --split-per-abi
```
The output installers will be built under:
`build/app/outputs/flutter-apk/app-arm64-v8a-release.apk`
