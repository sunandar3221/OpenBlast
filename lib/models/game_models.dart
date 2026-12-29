import 'package:material_ui/material_ui.dart';

/// Describes a 3D beveled glossy tile color palette.
class BlockColorPalette {
  final String id;
  final Color base;
  final Color highlightTop;
  final Color highlightLeft;
  final Color shadowBottom;
  final Color shadowRight;
  final Color border;

  const BlockColorPalette({
    required this.id,
    required this.base,
    required this.highlightTop,
    required this.highlightLeft,
    required this.shadowBottom,
    required this.shadowRight,
    required this.border,
  });
}

/// Defines a polyomino piece shape in normalized 2D binary matrix form.
class BlockShape {
  final String id;
  final String name;
  final List<List<int>> matrix;
  final int weight;
  final int defaultColorIndex;

  const BlockShape({
    required this.id,
    required this.name,
    required this.matrix,
    required this.weight,
    required this.defaultColorIndex,
  });

  int get rows => matrix.length;
  int get cols => matrix.first.length;

  int get cellCount {
    int count = 0;
    for (final row in matrix) {
      for (final cell in row) {
        if (cell == 1) count++;
      }
    }
    return count;
  }
}

/// An active piece instance sitting in the player's 3-slot tray.
class TrayPiece {
  final int instanceId;
  final BlockShape shape;
  final int colorIndex;
  final bool used;

  const TrayPiece({
    required this.instanceId,
    required this.shape,
    required this.colorIndex,
    this.used = false,
  });

  TrayPiece copyWith({bool? used}) {
    return TrayPiece(
      instanceId: instanceId,
      shape: shape,
      colorIndex: colorIndex,
      used: used ?? this.used,
    );
  }
}

/// A pre-filled cell coordinate used for Adventure level board presets.
class PresetCell {
  final int row;
  final int col;
  final int colorIndex;

  const PresetCell(this.row, this.col, this.colorIndex);
}

/// Structured configuration for a single Adventure level.
class LevelConfig {
  final int levelNumber;
  final int targetScore;
  final int targetLines;
  final String difficultyLabel;
  final List<PresetCell> presetCells;

  const LevelConfig({
    required this.levelNumber,
    required this.targetScore,
    required this.targetLines,
    required this.difficultyLabel,
    required this.presetCells,
  });
}

/// Achievement / medal item shown in the Medals dialog.
enum AchievementIconType {
  sparkles,
  layers,
  flame,
  crown,
  compass,
  trophy,
  star,
  bolt,
}

class AchievementItem {
  final String id;
  final String title;
  final String description;
  final int targetValue;
  final String metricKey;
  final AchievementIconType iconType;

  const AchievementItem({
    required this.id,
    required this.title,
    required this.description,
    required this.targetValue,
    required this.metricKey,
    required this.iconType,
  });
}

/// Home screen primary action button configuration.
enum HomeActionType { adventure, classic, blitz, achievements }

class HomeMenuItem {
  final String id;
  final String label;
  final HomeActionType action;
  final IconData icon;
  final Color baseColor;
  final Color bevelColor;
  final bool showNotificationDot;

  const HomeMenuItem({
    required this.id,
    required this.label,
    required this.action,
    required this.icon,
    required this.baseColor,
    required this.bevelColor,
    this.showNotificationDot = false,
  });
}

/// User-configurable game settings persisted on device.
class GameSettings {
  final bool soundEnabled;
  final bool bgmEnabled;
  final bool hapticsEnabled;
  final String languageCode;

  const GameSettings({
    this.soundEnabled = true,
    this.bgmEnabled = true,
    this.hapticsEnabled = true,
    this.languageCode = 'auto',
  });

  GameSettings copyWith({
    bool? soundEnabled,
    bool? bgmEnabled,
    bool? hapticsEnabled,
    String? languageCode,
  }) {
    return GameSettings(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      bgmEnabled: bgmEnabled ?? this.bgmEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      languageCode: languageCode ?? this.languageCode,
    );
  }
}

/// Encrypted & HMAC-signed diamond balance and permanent unlocks.
class DiamondState {
  final int diamonds;
  final bool blitzUnlocked;
  final bool adventurePackUnlocked;
  final Set<int> rewardedLevels;
  final int highestUnlockedLevel;
  final bool tamperedDetected;

  const DiamondState({
    this.diamonds = 0,
    this.blitzUnlocked = false,
    this.adventurePackUnlocked = false,
    this.rewardedLevels = const {},
    this.highestUnlockedLevel = 1,
    this.tamperedDetected = false,
  });

  DiamondState copyWith({
    int? diamonds,
    bool? blitzUnlocked,
    bool? adventurePackUnlocked,
    Set<int>? rewardedLevels,
    int? highestUnlockedLevel,
    bool? tamperedDetected,
  }) {
    return DiamondState(
      diamonds: diamonds ?? this.diamonds,
      blitzUnlocked: blitzUnlocked ?? this.blitzUnlocked,
      adventurePackUnlocked: adventurePackUnlocked ?? this.adventurePackUnlocked,
      rewardedLevels: rewardedLevels ?? this.rewardedLevels,
      highestUnlockedLevel: highestUnlockedLevel ?? this.highestUnlockedLevel,
      tamperedDetected: tamperedDetected ?? this.tamperedDetected,
    );
  }
}

enum GameMode { classic, adventure, blitz }

enum AppRoute { home, adventure, playing, gameOver, levelComplete }

/// Persisted player progress metrics.
class PlayerProgress {
  final int bestScore;
  final int unlockedLevel;
  final Set<int> completedLevels;
  final int dailyStreak;
  final String lastPlayDate;
  final int totalLinesCleared;
  final int maxCombo;
  final int gamesPlayed;

  const PlayerProgress({
    this.bestScore = 0,
    this.unlockedLevel = 1,
    this.completedLevels = const {},
    this.dailyStreak = 0,
    this.lastPlayDate = '',
    this.totalLinesCleared = 0,
    this.maxCombo = 0,
    this.gamesPlayed = 0,
  });

  PlayerProgress copyWith({
    int? bestScore,
    int? unlockedLevel,
    Set<int>? completedLevels,
    int? dailyStreak,
    String? lastPlayDate,
    int? totalLinesCleared,
    int? maxCombo,
    int? gamesPlayed,
  }) {
    return PlayerProgress(
      bestScore: bestScore ?? this.bestScore,
      unlockedLevel: unlockedLevel ?? this.unlockedLevel,
      completedLevels: completedLevels ?? this.completedLevels,
      dailyStreak: dailyStreak ?? this.dailyStreak,
      lastPlayDate: lastPlayDate ?? this.lastPlayDate,
      totalLinesCleared: totalLinesCleared ?? this.totalLinesCleared,
      maxCombo: maxCombo ?? this.maxCombo,
      gamesPlayed: gamesPlayed ?? this.gamesPlayed,
    );
  }
}

/// Floating animated score/combo callout on the board.
class FloatingFeedback {
  final int id;
  final String text;
  final Color color;
  final double anchorX;
  final double anchorY;
  final bool isCombo;

  const FloatingFeedback({
    required this.id,
    required this.text,
    required this.color,
    required this.anchorX,
    required this.anchorY,
    this.isCombo = false,
  });
}

/// Shatter particle burst when a tile is cleared.
class ClearParticle {
  double x;
  double y;
  double vx;
  double vy;
  double size;
  Color color;
  double life;

  ClearParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.color,
    this.life = 1.0,
  });
}
