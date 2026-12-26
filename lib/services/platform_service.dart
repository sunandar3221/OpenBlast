import 'package:flutter/services.dart';
import '../models/game_models.dart';

/// Bridges Dart to native Android SharedPreferences and lightweight synthesized AudioTrack SFX/BGM.
/// Zero external pub plugins required, keeping release builds clean and fast.
class PlatformService {
  PlatformService._();
  static final PlatformService instance = PlatformService._();

  static const MethodChannel _channel = MethodChannel('com.openblast/platform');

  Future<PlayerProgress> loadProgress() async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>('loadProgress');
      if (raw == null) return const PlayerProgress();
      final completedList = (raw['completedLevels'] as String? ?? '')
          .split(',')
          .where((s) => s.isNotEmpty)
          .map(int.tryParse)
          .whereType<int>()
          .toSet();
      return PlayerProgress(
        bestScore: (raw['bestScore'] as int?) ?? 0,
        unlockedLevel: ((raw['unlockedLevel'] as int?) ?? 1).clamp(1, 96),
        completedLevels: completedList,
        dailyStreak: (raw['dailyStreak'] as int?) ?? 0,
        lastPlayDate: (raw['lastPlayDate'] as String?) ?? '',
        totalLinesCleared: (raw['totalLinesCleared'] as int?) ?? 0,
        maxCombo: (raw['maxCombo'] as int?) ?? 0,
        gamesPlayed: (raw['gamesPlayed'] as int?) ?? 0,
      );
    } catch (_) {
      return const PlayerProgress();
    }
  }

  Future<void> saveProgress(PlayerProgress progress) async {
    try {
      await _channel.invokeMethod('saveProgress', {
        'bestScore': progress.bestScore,
        'unlockedLevel': progress.unlockedLevel,
        'completedLevels': progress.completedLevels.join(','),
        'dailyStreak': progress.dailyStreak,
        'lastPlayDate': progress.lastPlayDate,
        'totalLinesCleared': progress.totalLinesCleared,
        'maxCombo': progress.maxCombo,
        'gamesPlayed': progress.gamesPlayed,
      });
    } catch (_) {
      // Safe fallback when running on non-Android host tests.
    }
  }

  Future<GameSettings> loadSettings() async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>('loadSettings');
      if (raw == null) return const GameSettings();
      return GameSettings(
        soundEnabled: (raw['soundEnabled'] as bool?) ?? true,
        bgmEnabled: (raw['bgmEnabled'] as bool?) ?? true,
        hapticsEnabled: (raw['hapticsEnabled'] as bool?) ?? true,
      );
    } catch (_) {
      return const GameSettings();
    }
  }

  Future<void> saveSettings(GameSettings settings) async {
    try {
      await _channel.invokeMethod('saveSettings', {
        'soundEnabled': settings.soundEnabled,
        'bgmEnabled': settings.bgmEnabled,
        'hapticsEnabled': settings.hapticsEnabled,
      });
    } catch (_) {}
  }

  Future<void> resetAllData() async {
    try {
      await _channel.invokeMethod('resetAllData');
    } catch (_) {}
  }

  void playSfx(String type, {required bool enabled}) {
    if (!enabled) return;
    _channel.invokeMethod('playSfx', {'type': type}).catchError((_) {});
  }

  void setBgmEnabled(bool enabled) {
    _channel.invokeMethod('setBgm', {'enabled': enabled}).catchError((_) {});
  }

  void triggerHaptic({required bool enabled, bool heavy = false}) {
    if (!enabled) return;
    if (heavy) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }
}
