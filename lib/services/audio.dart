import 'package:flutter/services.dart';

class AudioService {
  bool _isMuted = false;
  double _volume = 0.5;

  void updateSettings({required bool isMuted, required double volume}) {
    _isMuted = isMuted;
    _volume = volume;
  }

  void playTaskCheck() {
    if (_isMuted || _volume <= 0) return;
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.mediumImpact();
  }

  void playBlockCheck() {
    if (_isMuted || _volume <= 0) return;
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.mediumImpact();
  }

  void playLevelUp() {
    if (_isMuted || _volume <= 0) return;
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.heavyImpact();
    // Simulate retro fanfare with delayed clicks on supported systems
    Future.delayed(const Duration(milliseconds: 100), () => HapticFeedback.mediumImpact());
    Future.delayed(const Duration(milliseconds: 200), () => HapticFeedback.heavyImpact());
  }

  void playAchievement() {
    if (_isMuted || _volume <= 0) return;
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.selectionClick();
  }

  void playTimerAlarm() {
    if (_isMuted || _volume <= 0) return;
    // Repeated pulses
    for (int i = 0; i < 3; i++) {
      Future.delayed(Duration(milliseconds: i * 300), () {
        SystemSound.play(SystemSoundType.click);
        HapticFeedback.vibrate();
      });
    }
  }

  void playPrestige() {
    if (_isMuted || _volume <= 0) return;
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.vibrate();
  }
}
