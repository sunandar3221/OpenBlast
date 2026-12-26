import 'package:material_ui/material_ui.dart';
import '../models/game_models.dart';
import '../theme/app_theme.dart';

/// Vibrant 3D beveled block color palettes.
const List<BlockColorPalette> kBlockColors = [
  BlockColorPalette(
    id: 'crimson',
    base: Color(0xFFD63B38),
    highlightTop: Color(0xFFF06764),
    highlightLeft: Color(0xFFE34D4A),
    shadowBottom: Color(0xFF9E1F1D),
    shadowRight: Color(0xFFB52B28),
    border: Color(0xFF6B1412),
  ),
  BlockColorPalette(
    id: 'royal_blue',
    base: Color(0xFF3969E8),
    highlightTop: Color(0xFF6A92FF),
    highlightLeft: Color(0xFF4F7BF5),
    shadowBottom: Color(0xFF1F42A6),
    shadowRight: Color(0xFF2851C4),
    border: Color(0xFF152C70),
  ),
  BlockColorPalette(
    id: 'indigo',
    base: Color(0xFF5354B8),
    highlightTop: Color(0xFF7D7EE0),
    highlightLeft: Color(0xFF6768CF),
    shadowBottom: Color(0xFF343582),
    shadowRight: Color(0xFF414299),
    border: Color(0xFF212257),
  ),
  BlockColorPalette(
    id: 'emerald',
    base: Color(0xFF1EC47E),
    highlightTop: Color(0xFF52E3A6),
    highlightLeft: Color(0xFF34D490),
    shadowBottom: Color(0xFF0E8753),
    shadowRight: Color(0xFF14A366),
    border: Color(0xFF085C38),
  ),
  BlockColorPalette(
    id: 'amber',
    base: Color(0xFFF2AA1D),
    highlightTop: Color(0xFFFFD05C),
    highlightLeft: Color(0xFFFFBD38),
    shadowBottom: Color(0xFFB57200),
    shadowRight: Color(0xFFD48906),
    border: Color(0xFF7A4D00),
  ),
  BlockColorPalette(
    id: 'violet',
    base: Color(0xFF9D44D9),
    highlightTop: Color(0xFFC778FA),
    highlightLeft: Color(0xFFB35CED),
    shadowBottom: Color(0xFF692099),
    shadowRight: Color(0xFF8130B8),
    border: Color(0xFF451269),
  ),
  BlockColorPalette(
    id: 'cyan',
    base: Color(0xFF1DB3E6),
    highlightTop: Color(0xFF5AD4FF),
    highlightLeft: Color(0xFF39C3F2),
    shadowBottom: Color(0xFF0B79A3),
    shadowRight: Color(0xFF1193C4),
    border: Color(0xFF06516E),
  ),
];

/// Complete catalog of polyomino shapes for the 8x8 board.
const List<BlockShape> kBlockShapes = [
  BlockShape(
    id: 'dot',
    name: 'Titik',
    matrix: [
      [1],
    ],
    weight: 4,
    defaultColorIndex: 4,
  ),
  BlockShape(
    id: 'h2',
    name: 'Garis 2H',
    matrix: [
      [1, 1],
    ],
    weight: 7,
    defaultColorIndex: 6,
  ),
  BlockShape(
    id: 'v2',
    name: 'Garis 2V',
    matrix: [
      [1],
      [1],
    ],
    weight: 7,
    defaultColorIndex: 6,
  ),
  BlockShape(
    id: 'h3',
    name: 'Garis 3H',
    matrix: [
      [1, 1, 1],
    ],
    weight: 9,
    defaultColorIndex: 1,
  ),
  BlockShape(
    id: 'v3',
    name: 'Garis 3V',
    matrix: [
      [1],
      [1],
      [1],
    ],
    weight: 9,
    defaultColorIndex: 1,
  ),
  BlockShape(
    id: 'h4',
    name: 'Garis 4H',
    matrix: [
      [1, 1, 1, 1],
    ],
    weight: 6,
    defaultColorIndex: 3,
  ),
  BlockShape(
    id: 'v4',
    name: 'Garis 4V',
    matrix: [
      [1],
      [1],
      [1],
      [1],
    ],
    weight: 6,
    defaultColorIndex: 3,
  ),
  BlockShape(
    id: 'h5',
    name: 'Garis 5H',
    matrix: [
      [1, 1, 1, 1, 1],
    ],
    weight: 3,
    defaultColorIndex: 0,
  ),
  BlockShape(
    id: 'v5',
    name: 'Garis 5V',
    matrix: [
      [1],
      [1],
      [1],
      [1],
      [1],
    ],
    weight: 3,
    defaultColorIndex: 0,
  ),
  BlockShape(
    id: 'sq2',
    name: 'Kotak 2x2',
    matrix: [
      [1, 1],
      [1, 1],
    ],
    weight: 10,
    defaultColorIndex: 4,
  ),
  BlockShape(
    id: 'sq3',
    name: 'Kotak 3x3',
    matrix: [
      [1, 1, 1],
      [1, 1, 1],
      [1, 1, 1],
    ],
    weight: 4,
    defaultColorIndex: 0,
  ),
  BlockShape(
    id: 'rect2x3',
    name: 'Balok 2x3',
    matrix: [
      [1, 1],
      [1, 1],
      [1, 1],
    ],
    weight: 5,
    defaultColorIndex: 2,
  ),
  BlockShape(
    id: 'rect3x2',
    name: 'Balok 3x2',
    matrix: [
      [1, 1, 1],
      [1, 1, 1],
    ],
    weight: 5,
    defaultColorIndex: 2,
  ),
  BlockShape(
    id: 'mini_l1',
    name: 'Sudut A',
    matrix: [
      [1, 0],
      [1, 1],
    ],
    weight: 8,
    defaultColorIndex: 2,
  ),
  BlockShape(
    id: 'mini_l2',
    name: 'Sudut B',
    matrix: [
      [0, 1],
      [1, 1],
    ],
    weight: 8,
    defaultColorIndex: 2,
  ),
  BlockShape(
    id: 'mini_l3',
    name: 'Sudut C',
    matrix: [
      [1, 1],
      [1, 0],
    ],
    weight: 8,
    defaultColorIndex: 5,
  ),
  BlockShape(
    id: 'mini_l4',
    name: 'Sudut D',
    matrix: [
      [1, 1],
      [0, 1],
    ],
    weight: 8,
    defaultColorIndex: 5,
  ),
  BlockShape(
    id: 'big_l1',
    name: 'Siku Besar A',
    matrix: [
      [1, 0],
      [1, 0],
      [1, 1],
    ],
    weight: 7,
    defaultColorIndex: 2,
  ),
  BlockShape(
    id: 'big_l2',
    name: 'Siku Besar B',
    matrix: [
      [0, 1],
      [0, 1],
      [1, 1],
    ],
    weight: 7,
    defaultColorIndex: 1,
  ),
  BlockShape(
    id: 'corner3_a',
    name: 'Siku 3x3 A',
    matrix: [
      [1, 0, 0],
      [1, 0, 0],
      [1, 1, 1],
    ],
    weight: 4,
    defaultColorIndex: 0,
  ),
  BlockShape(
    id: 'corner3_b',
    name: 'Siku 3x3 B',
    matrix: [
      [1, 1, 1],
      [0, 0, 1],
      [0, 0, 1],
    ],
    weight: 4,
    defaultColorIndex: 5,
  ),
  BlockShape(
    id: 't_down',
    name: 'Bentuk T',
    matrix: [
      [1, 1, 1],
      [0, 1, 0],
    ],
    weight: 6,
    defaultColorIndex: 5,
  ),
  BlockShape(
    id: 's_shape',
    name: 'Bentuk S',
    matrix: [
      [0, 1, 1],
      [1, 1, 0],
    ],
    weight: 5,
    defaultColorIndex: 3,
  ),
  BlockShape(
    id: 'z_shape',
    name: 'Bentuk Z',
    matrix: [
      [1, 1, 0],
      [0, 1, 1],
    ],
    weight: 5,
    defaultColorIndex: 0,
  ),
];

/// Diamond economy constants (earned purely by playing; never sold).
const int kDiamondRewardAdventure = 10;
const int kDiamondRewardClassicMilestone = 10;
const int kClassicMilestoneScore = 10000;
const int kDiamondCostRevive = 5;
const int kDiamondCostBlitzMode = 50;
const int kDiamondCostAdventureExpansion = 100;
const int kBaseAdventureLevels = 96;
const int kTotalAdventureLevels = 200;

/// Home screen action menu items rendered in the bottom button stack.
const List<HomeMenuItem> kHomeMenuItems = [
  HomeMenuItem(
    id: 'adventure',
    label: 'Petualangan',
    action: HomeActionType.adventure,
    icon: Icons.location_on_rounded,
    baseColor: AppColors.orangeBtn,
    bevelColor: AppColors.orangeBtnBevel,
    showNotificationDot: true,
  ),
  HomeMenuItem(
    id: 'classic',
    label: 'Klasik',
    action: HomeActionType.classic,
    icon: Icons.all_inclusive_rounded,
    baseColor: AppColors.tealBtn,
    bevelColor: AppColors.tealBtnBevel,
  ),
  HomeMenuItem(
    id: 'blitz',
    label: 'Mode Ledakan',
    action: HomeActionType.blitz,
    icon: Icons.local_fire_department_rounded,
    baseColor: Color(0xFFA23CE8),
    bevelColor: Color(0xFF6B1DA3),
  ),
  HomeMenuItem(
    id: 'achievements',
    label: 'Pencapaian',
    action: HomeActionType.achievements,
    icon: Icons.workspace_premium_rounded,
    baseColor: AppColors.cyanBtn,
    bevelColor: AppColors.cyanBtnBevel,
  ),
];

/// Structured achievements list evaluated dynamically against PlayerProgress.
const List<AchievementItem> kAchievements = [
  AchievementItem(
    id: 'first_game',
    title: 'Langkah Pertama',
    description: 'Selesaikan 1 permainan OpenBlast',
    targetValue: 1,
    metricKey: 'gamesPlayed',
    iconType: AchievementIconType.sparkles,
  ),
  AchievementItem(
    id: 'line_10',
    title: 'Pembersih Baris',
    description: 'Hapus total 10 baris atau kolom',
    targetValue: 10,
    metricKey: 'totalLinesCleared',
    iconType: AchievementIconType.layers,
  ),
  AchievementItem(
    id: 'combo_3',
    title: 'Ahli Kombo',
    description: 'Raih kombo beruntun minimal x3',
    targetValue: 3,
    metricKey: 'maxCombo',
    iconType: AchievementIconType.flame,
  ),
  AchievementItem(
    id: 'score_500',
    title: 'Skor Perunggu',
    description: 'Capai skor terbaik 500 poin',
    targetValue: 500,
    metricKey: 'bestScore',
    iconType: AchievementIconType.star,
  ),
  AchievementItem(
    id: 'adv_5',
    title: 'Penjelajah Pemula',
    description: 'Tuntaskan 5 level Petualangan',
    targetValue: 5,
    metricKey: 'completedLevels',
    iconType: AchievementIconType.compass,
  ),
  AchievementItem(
    id: 'line_50',
    title: 'Jagoan Blok',
    description: 'Hapus total 50 baris atau kolom',
    targetValue: 50,
    metricKey: 'totalLinesCleared',
    iconType: AchievementIconType.bolt,
  ),
  AchievementItem(
    id: 'score_2000',
    title: 'Rekor Emas',
    description: 'Capai skor terbaik 2.000 poin',
    targetValue: 2000,
    metricKey: 'bestScore',
    iconType: AchievementIconType.crown,
  ),
  AchievementItem(
    id: 'adv_20',
    title: 'Juara OpenBlast',
    description: 'Tuntaskan 20 level Petualangan',
    targetValue: 20,
    metricKey: 'completedLevels',
    iconType: AchievementIconType.trophy,
  ),
];

/// Tower/pyramid silhouette rows for the base 96 Adventure levels (top to bottom).
/// Each entry specifies [startLevel, count, leftOffsetColumns] on an 11-column grid.
const List<List<int>> kAdventureSilhouette = [
  [94, 3, 4], // top crown: 94..96
  [88, 6, 2],
  [81, 7, 2],
  [73, 8, 1],
  [65, 8, 1],
  [56, 9, 1],
  [48, 8, 2],
  [41, 7, 2],
  [35, 6, 2],
  [29, 6, 3],
  [21, 8, 2],
  [12, 9, 1],
  [1, 11, 0], // base row: 1..11
];

/// Generates 200 balanced Adventure levels (1–96 free, 97–200 diamond expansion pack).
final List<LevelConfig> kAdventureLevels = List.generate(kTotalAdventureLevels, (index) {
  final level = index + 1;
  final tier = level <= 15
      ? 'Mudah'
      : level <= 45
          ? 'Sedang'
          : level <= 96
              ? 'Sulit'
              : level <= 150
                  ? 'Master'
                  : 'Legenda';

  final targetScore = 180 + (level - 1) * 55;
  final targetLines = 3 + ((level - 1) ~/ 6);

  // Build deterministic starting blocks so each level feels distinct.
  final preset = <PresetCell>[];
  final seedCount = 6 + (level % 14);
  for (int i = 0; i < seedCount; i++) {
    final r = ((level * 7 + i * 5) % 6) + 1; // keep outer rows roomy
    final c = (level * 3 + i * 3 + (r * 2)) % 8;
    // Prevent accidental full rows on start
    final alreadyInRow = preset.where((p) => p.row == r).length;
    final alreadyExists = preset.any((p) => p.row == r && p.col == c);
    if (!alreadyExists && alreadyInRow < 5) {
      final colorIdx = (level + r + c) % kBlockColors.length;
      preset.add(PresetCell(r, c, colorIdx));
    }
  }

  return LevelConfig(
    levelNumber: level,
    targetScore: targetScore,
    targetLines: targetLines,
    difficultyLabel: tier,
    presetCells: preset,
  );
});

/// Positive Indonesian callouts shown when clearing lines or chaining combos.
const List<String> kLineClearCallouts = [
  'Bagus!',
  'Keren!',
  'Hebat!',
  'Luar Biasa!',
  'Mantap!',
];
