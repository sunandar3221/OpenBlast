import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/game_models.dart';

/// Bridges Dart to native Android SharedPreferences, synthesized AudioTrack SFX/BGM,
/// and external URL opening. Zero extra pub plugins required.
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
        unlockedLevel: ((raw['unlockedLevel'] as int?) ?? 1).clamp(1, 200),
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

  DiamondState _parseVault(Map<String, dynamic>? raw) {
    if (raw == null) return const DiamondState();
    final rewardedSet = (raw['rewardedLevels'] as String? ?? '')
        .split(',')
        .where((s) => s.isNotEmpty)
        .map(int.tryParse)
        .whereType<int>()
        .toSet();
    return DiamondState(
      diamonds: (raw['diamonds'] as int?) ?? 0,
      blitzUnlocked: (raw['blitzUnlocked'] as bool?) ?? false,
      adventurePackUnlocked: (raw['adventurePackUnlocked'] as bool?) ?? false,
      rewardedLevels: rewardedSet,
      highestUnlockedLevel: ((raw['highestUnlockedLevel'] as int?) ?? 1).clamp(1, 200),
      tamperedDetected: (raw['tamperedDetected'] as bool?) ?? false,
    );
  }

  Future<DiamondState> loadVault() async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>('loadVault');
      return _parseVault(raw);
    } catch (_) {
      return const DiamondState();
    }
  }

  Future<DiamondState> earnDiamonds(int amount) async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>('earnDiamonds', {
        'amount': amount,
      });
      return _parseVault(raw);
    } catch (_) {
      return const DiamondState();
    }
  }

  Future<({bool awarded, DiamondState state})> claimAdventureReward(
    int levelNumber,
    int amount,
  ) async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'claimAdventureReward',
        {
          'levelNumber': levelNumber,
          'amount': amount,
        },
      );
      if (raw == null) {
        return (awarded: false, state: const DiamondState());
      }
      return (
        awarded: (raw['awarded'] as bool?) ?? false,
        state: _parseVault(raw),
      );
    } catch (_) {
      return (awarded: false, state: const DiamondState());
    }
  }

  Future<({bool ok, DiamondState state})> spendDiamonds(
    int amount, {
    String unlockType = '',
  }) async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>('spendDiamonds', {
        'amount': amount,
        'unlockType': unlockType,
      });
      if (raw == null) {
        return (ok: false, state: const DiamondState());
      }
      return (
        ok: (raw['ok'] as bool?) ?? false,
        state: _parseVault(raw),
      );
    } catch (_) {
      return (ok: false, state: const DiamondState());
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

  Future<void> saveGameSession(String key, Map<String, dynamic> data) async {
    try {
      await _channel.invokeMethod('saveGameSession', {
        'key': key,
        'json': jsonEncode(data),
      });
    } catch (_) {}
  }

  Future<Map<String, dynamic>?> loadGameSession(String key) async {
    try {
      final jsonStr = await _channel.invokeMethod<String>('loadGameSession', {
        'key': key,
      });
      if (jsonStr == null || jsonStr.isEmpty) return null;
      final decoded = jsonDecode(jsonStr);
      if (decoded is Map<String, dynamic>) return decoded;
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearGameSession(String key) async {
    try {
      await _channel.invokeMethod('clearGameSession', {
        'key': key,
      });
    } catch (_) {}
  }

  Future<GameSettings> loadSettings() async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>('loadSettings');
      if (raw == null) return const GameSettings();
      return GameSettings(
        soundEnabled: (raw['soundEnabled'] as bool?) ?? true,
        bgmEnabled: (raw['bgmEnabled'] as bool?) ?? true,
        hapticsEnabled: (raw['hapticsEnabled'] as bool?) ?? true,
        languageCode: (raw['languageCode'] as String?) ?? 'auto',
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
        'languageCode': settings.languageCode,
      });
    } catch (_) {}
  }

  Future<void> resetAllData() async {
    try {
      await _channel.invokeMethod('resetAllData');
    } catch (_) {}
  }

  Future<bool> openUrl(String url) async {
    try {
      final ok = await _channel.invokeMethod<bool>('openUrl', {'url': url});
      return ok ?? false;
    } catch (_) {
      return false;
    }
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
