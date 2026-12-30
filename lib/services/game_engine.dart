import 'dart:math';
import '../data/game_data.dart';
import '../models/game_models.dart';

/// Pure result returned after placing a tray piece on the 8x8 board.
class PlacementResult {
  final bool placed;
  final int pointsEarned;
  final int linesCleared;
  final List<int> clearedRows;
  final List<int> clearedCols;
  final int newCombo;
  final bool isNewBest;
  final bool isLevelComplete;
  final bool isGameOver;
  final bool bombExploded;
  final int bombsDefused;
  final int diamondsEarned;
  final List<PresetCell> clearedCells;

  const PlacementResult({
    required this.placed,
    this.pointsEarned = 0,
    this.linesCleared = 0,
    this.clearedRows = const [],
    this.clearedCols = const [],
    this.newCombo = 0,
    this.isNewBest = false,
    this.isLevelComplete = false,
    this.isGameOver = false,
    this.bombExploded = false,
    this.bombsDefused = 0,
    this.diamondsEarned = 0,
    this.clearedCells = const [],
  });
}

/// Preview state computed while dragging a piece over the board.
class PlacementPreview {
  final int row;
  final int col;
  final bool canPlace;
  final Set<int> previewClearRows;
  final Set<int> previewClearCols;

  const PlacementPreview({
    required this.row,
    required this.col,
    required this.canPlace,
    this.previewClearRows = const {},
    this.previewClearCols = const {},
  });
}

/// Core 8x8 Block Blast game state and rules engine.
/// Supports Classic, Adventure (200 levels), and Mode Ledakan (time bombs & bonus points).
class GameEngine {
  static const int boardSize = 8;

  final Random _random = Random();
  late List<List<int?>> board;
  late List<TrayPiece> tray;

  /// Active countdown bombs in Mode Ledakan, keyed by "row,col" -> remaining moves.
  Map<String, int> bombs = {};

  GameMode mode = GameMode.classic;
  LevelConfig? currentLevel;

  int score = 0;
  int linesClearedInRun = 0;
  int combo = 0;
  int movesWithoutClear = 0;
  int blitzMoves = 0;
  int bombsDefusedTotal = 0;
  int classicMilestoneAwarded = 0;
  int _nextInstanceId = 1;
  bool achievedNewBestThisRun = false;

  GameEngine() {
    resetClassic();
  }

  static String bombKey(int r, int c) => '$r,$c';

  void resetClassic() {
    mode = GameMode.classic;
    currentLevel = null;
    score = 0;
    linesClearedInRun = 0;
    combo = 0;
    movesWithoutClear = 0;
    blitzMoves = 0;
    bombsDefusedTotal = 0;
    classicMilestoneAwarded = 0;
    bombs = {};
    achievedNewBestThisRun = false;
    board = List.generate(boardSize, (_) => List<int?>.filled(boardSize, null));
    _spawnTray();
  }

  void startBlitzMode() {
    mode = GameMode.blitz;
    currentLevel = null;
    score = 0;
    linesClearedInRun = 0;
    combo = 0;
    movesWithoutClear = 0;
    blitzMoves = 0;
    bombsDefusedTotal = 0;
    classicMilestoneAwarded = 0;
    bombs = {};
    achievedNewBestThisRun = false;
    board = List.generate(boardSize, (_) => List<int?>.filled(boardSize, null));
    // Place a playful starter cluster with 1 starter bomb so action starts immediately.
    board[3][3] = 0;
    board[3][4] = 4;
    board[4][3] = 5;
    bombs[bombKey(3, 3)] = 8;
    _spawnTray();
  }

  void startAdventureLevel(LevelConfig level) {
    mode = GameMode.adventure;
    currentLevel = level;
    score = 0;
    linesClearedInRun = 0;
    combo = 0;
    movesWithoutClear = 0;
    blitzMoves = 0;
    bombsDefusedTotal = 0;
    classicMilestoneAwarded = 0;
    bombs = {};
    achievedNewBestThisRun = false;
    board = List.generate(boardSize, (_) => List<int?>.filled(boardSize, null));
    for (final cell in level.presetCells) {
      if (cell.row >= 0 && cell.row < boardSize && cell.col >= 0 && cell.col < boardSize) {
        board[cell.row][cell.col] = cell.colorIndex;
      }
    }
    _spawnTray();
  }

  /// Revives the player after running out of space or a bomb explosion:
  /// clears the center 4x4 region, extends any remaining bombs, and spawns fresh fittable pieces.
  void revive() {
    for (int r = 2; r <= 5; r++) {
      for (int c = 2; c <= 5; c++) {
        board[r][c] = null;
        bombs.remove(bombKey(r, c));
      }
    }
    // Reset remaining bomb countdowns safely so player gets breathing room.
    final refreshed = <String, int>{};
    for (final entry in bombs.entries) {
      refreshed[entry.key] = max(entry.value, 6);
    }
    bombs = refreshed;
    _spawnTray();
  }

  /// Checks whether [shape] can be placed with top-left at ([row], [col]).
  bool canPlace(BlockShape shape, int row, int col) {
    for (int r = 0; r < shape.rows; r++) {
      for (int c = 0; c < shape.cols; c++) {
        if (shape.matrix[r][c] == 0) continue;
        final tr = row + r;
        final tc = col + c;
        if (tr < 0 || tr >= boardSize || tc < 0 || tc >= boardSize) {
          return false;
        }
        if (board[tr][tc] != null) return false;
      }
    }
    return true;
  }

  /// Returns true if [shape] fits anywhere on the current 8x8 board.
  bool canShapeFitAnywhere(BlockShape shape) {
    for (int r = 0; r <= boardSize - shape.rows; r++) {
      for (int c = 0; c <= boardSize - shape.cols; c++) {
        if (canPlace(shape, r, c)) return true;
      }
    }
    return false;
  }

  /// Computes placement validity and which rows/columns would clear if dropped here.
  PlacementPreview computePreview(TrayPiece piece, int row, int col) {
    final valid = canPlace(piece.shape, row, col);
    if (!valid) {
      return PlacementPreview(row: row, col: col, canPlace: false);
    }

    final clearRows = <int>{};
    final clearCols = <int>{};

    bool cellOccupied(int r, int c) {
      if (board[r][c] != null) return true;
      final lr = r - row;
      final lc = c - col;
      if (lr >= 0 && lr < piece.shape.rows && lc >= 0 && lc < piece.shape.cols) {
        return piece.shape.matrix[lr][lc] == 1;
      }
      return false;
    }

    for (int r = 0; r < boardSize; r++) {
      bool full = true;
      for (int c = 0; c < boardSize; c++) {
        if (!cellOccupied(r, c)) {
          full = false;
          break;
        }
      }
      if (full) clearRows.add(r);
    }

    for (int c = 0; c < boardSize; c++) {
      bool full = true;
      for (int r = 0; r < boardSize; r++) {
        if (!cellOccupied(r, c)) {
          full = false;
          break;
        }
      }
      if (full) clearCols.add(c);
    }

    return PlacementPreview(
      row: row,
      col: col,
      canPlace: true,
      previewClearRows: clearRows,
      previewClearCols: clearCols,
    );
  }

  /// Places [piece] at ([row], [col]), clears completed lines, updates bombs, score, combo & diamonds.
  PlacementResult placePiece(TrayPiece piece, int row, int col, int currentBestScore) {
    final trayIdx = tray.indexWhere((t) => t.instanceId == piece.instanceId && !t.used);
    if (trayIdx == -1 || !canPlace(piece.shape, row, col)) {
      return const PlacementResult(placed: false);
    }

    // Stamp piece onto board.
    for (int r = 0; r < piece.shape.rows; r++) {
      for (int c = 0; c < piece.shape.cols; c++) {
        if (piece.shape.matrix[r][c] == 1) {
          board[row + r][col + c] = piece.colorIndex;
        }
      }
    }

    // Mark tray piece as used.
    tray[trayIdx] = piece.copyWith(used: true);

    // Find full rows and columns.
    final fullRows = <int>[];
    final fullCols = <int>[];
    for (int r = 0; r < boardSize; r++) {
      if (board[r].every((cell) => cell != null)) {
        fullRows.add(r);
      }
    }
    for (int c = 0; c < boardSize; c++) {
      bool full = true;
      for (int r = 0; r < boardSize; r++) {
        if (board[r][c] == null) {
          full = false;
          break;
        }
      }
      if (full) fullCols.add(c);
    }

    // Record cleared cell coordinates for particle burst effects.
    final clearedCells = <PresetCell>[];
    final clearedKeys = <int>{};
    for (final r in fullRows) {
      for (int c = 0; c < boardSize; c++) {
        final key = r * boardSize + c;
        if (clearedKeys.add(key) && board[r][c] != null) {
          clearedCells.add(PresetCell(r, c, board[r][c]!));
        }
      }
    }
    for (final c in fullCols) {
      for (int r = 0; r < boardSize; r++) {
        final key = r * boardSize + c;
        if (clearedKeys.add(key) && board[r][c] != null) {
          clearedCells.add(PresetCell(r, c, board[r][c]!));
        }
      }
    }

    // Clear those cells and check defused bombs in Mode Ledakan.
    int defusedNow = 0;
    for (final cell in clearedCells) {
      board[cell.row][cell.col] = null;
      final bKey = bombKey(cell.row, cell.col);
      if (bombs.remove(bKey) != null) {
        defusedNow++;
        bombsDefusedTotal++;
      }
    }

    final clearedCount = fullRows.length + fullCols.length;
    int points = piece.shape.cellCount * 3;
    if (clearedCount > 0) {
      combo += 1;
      movesWithoutClear = 0;
      linesClearedInRun += clearedCount;
      // Balanced Block Blast-style scoring: rewarding multi-lines & combos without exploding too fast.
      final multiLineBonus = clearedCount >= 2 ? clearedCount * 25 : 0;
      final lineBase = clearedCount * 40 + multiLineBonus;
      final comboBonus = (combo - 1) * 45 * clearedCount;
      points += lineBase + comboBonus;

      // Signature All-Clear bonus if the entire 8x8 board is emptied.
      final boardEmpty = board.every((row) => row.every((cell) => cell == null));
      if (boardEmpty) {
        points += 300;
      }
    } else {
      movesWithoutClear += 1;
      // Give the player a full 3-piece tray grace window before resetting combo.
      if (movesWithoutClear >= 4) {
        combo = 0;
      }
    }

    // Bonus points for defusing time bombs!
    if (defusedNow > 0) {
      points += defusedNow * 120;
    }

    score += points;
    bool isNewBest = false;
    if (score > currentBestScore) {
      isNewBest = true;
      achievedNewBestThisRun = true;
    }

    // Classic mode: every 10,000 points awards +10 Diamonds.
    int diamondsEarned = 0;
    if (mode == GameMode.classic) {
      final reachedMilestone = score ~/ kClassicMilestoneScore;
      if (reachedMilestone > classicMilestoneAwarded) {
        final gained = reachedMilestone - classicMilestoneAwarded;
        diamondsEarned += gained * kDiamondRewardClassicMilestone;
        classicMilestoneAwarded = reachedMilestone;
      }
    }

    // Mode Ledakan: tick active bombs and spawn new ones periodically.
    bool bombExploded = false;
    if (mode == GameMode.blitz) {
      blitzMoves += 1;
      final nextBombs = <String, int>{};
      for (final entry in bombs.entries) {
        final nextCount = entry.value - 1;
        if (nextCount <= 0) {
          bombExploded = true;
        }
        nextBombs[entry.key] = nextCount.clamp(0, 99);
      }
      bombs = nextBombs;

      if (!bombExploded && (blitzMoves % 6 == 0 || bombs.isEmpty)) {
        _spawnBomb();
      }
    }

    // Refill tray once all 3 pieces are used.
    if (tray.every((t) => t.used)) {
      _spawnTray();
    }

    // Check Adventure completion condition.
    bool levelComplete = false;
    if (mode == GameMode.adventure && currentLevel != null) {
      if (score >= currentLevel!.targetScore ||
          linesClearedInRun >= currentLevel!.targetLines) {
        levelComplete = true;
        diamondsEarned += kDiamondRewardAdventure;
      }
    }

    // Check Game Over (no remaining tray piece fits anywhere or bomb exploded).
    bool gameOver = bombExploded;
    if (!levelComplete && !gameOver) {
      final remaining = tray.where((t) => !t.used).toList();
      gameOver = remaining.every((t) => !canShapeFitAnywhere(t.shape));
    }

    return PlacementResult(
      placed: true,
      pointsEarned: points,
      linesCleared: clearedCount,
      clearedRows: fullRows,
      clearedCols: fullCols,
      newCombo: combo,
      isNewBest: isNewBest,
      isLevelComplete: levelComplete,
      isGameOver: gameOver,
      bombExploded: bombExploded,
      bombsDefused: defusedNow,
      diamondsEarned: diamondsEarned,
      clearedCells: clearedCells,
    );
  }

  void _spawnBomb() {
    if (bombs.length >= 3) return;
    final candidates = <String>[];
    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        if (board[r][c] != null) {
          final k = bombKey(r, c);
          if (!bombs.containsKey(k)) candidates.add(k);
        }
      }
    }
    if (candidates.isNotEmpty) {
      final pick = candidates[_random.nextInt(candidates.length)];
      bombs[pick] = 7 + _random.nextInt(3); // 7..9 turns
    }
  }

  bool _canShapeClearAnyLine(BlockShape shape) {
    final dummy = TrayPiece(instanceId: -1, shape: shape, colorIndex: 0);
    for (int r = 0; r <= boardSize - shape.rows; r++) {
      for (int c = 0; c <= boardSize - shape.cols; c++) {
        final preview = computePreview(dummy, r, c);
        if (preview.canPlace &&
            (preview.previewClearRows.isNotEmpty ||
                preview.previewClearCols.isNotEmpty)) {
          return true;
        }
      }
    }
    return false;
  }

  /// Generates 3 new tray pieces, balancing fun Block Blast combo opportunities with real challenge.
  void _spawnTray() {
    final totalWeight = kBlockShapes.fold<int>(0, (sum, s) => sum + s.weight);
    BlockShape pickWeighted() {
      int roll = _random.nextInt(totalWeight);
      for (final shape in kBlockShapes) {
        roll -= shape.weight;
        if (roll < 0) return shape;
      }
      return kBlockShapes.first;
    }

    int occupied = 0;
    for (final row in board) {
      for (final cell in row) {
        if (cell != null) occupied++;
      }
    }
    final isCrowded = occupied >= 38; // ~60% full

    final waveColor = _random.nextInt(kBlockColors.length);
    final newTray = <TrayPiece>[];

    for (int i = 0; i < 3; i++) {
      BlockShape shape = pickWeighted();

      // Slot 0: 60% chance to offer a shape that can clear a line (if one exists)
      // to make combos feel rewarding like Block Blast without guaranteeing every clear.
      if (i == 0 && occupied >= 10 && _random.nextDouble() < 0.60) {
        final clearingShapes = kBlockShapes.where(_canShapeClearAnyLine).toList();
        if (clearingShapes.isNotEmpty) {
          shape = clearingShapes[_random.nextInt(clearingShapes.length)];
        }
      }

      // Ensure at least one reasonably fittable piece on slot 0 (or slot 1 when crowded).
      if ((i == 0 || (i == 1 && isCrowded)) && !canShapeFitAnywhere(shape)) {
        final fittable = kBlockShapes.where(canShapeFitAnywhere).toList();
        if (fittable.isNotEmpty) {
          fittable.sort((a, b) => a.cellCount.compareTo(b.cellCount));
          final pool = fittable.take(min(6, fittable.length)).toList();
          shape = pool[_random.nextInt(pool.length)];
        }
      }

      final colorIdx = (i == 1 && _random.nextBool())
          ? (waveColor + 2) % kBlockColors.length
          : waveColor;
      newTray.add(
        TrayPiece(
          instanceId: _nextInstanceId++,
          shape: shape,
          colorIndex: colorIdx,
        ),
      );
    }

    tray = newTray;
  }

  /// Returns true if the current run has any blocks on the board or points earned.
  bool get hasActiveProgress {
    if (score > 0 || linesClearedInRun > 0) return true;
    for (final row in board) {
      for (final cell in row) {
        if (cell != null) return true;
      }
    }
    return false;
  }

  /// Serializes the active board, tray, bombs, and counters to a JSON-safe map.
  Map<String, dynamic> toSessionJson() {
    return {
      'mode': mode.name,
      'levelNumber': currentLevel?.levelNumber,
      'score': score,
      'linesClearedInRun': linesClearedInRun,
      'combo': combo,
      'movesWithoutClear': movesWithoutClear,
      'blitzMoves': blitzMoves,
      'bombsDefusedTotal': bombsDefusedTotal,
      'classicMilestoneAwarded': classicMilestoneAwarded,
      'bombs': bombs,
      'achievedNewBestThisRun': achievedNewBestThisRun,
      'board': board.map((row) => row.toList()).toList(),
      'tray': tray
          .map(
            (piece) => {
              'shapeId': piece.shape.id,
              'colorIndex': piece.colorIndex,
              'used': piece.used,
            },
          )
          .toList(),
    };
  }

  /// Restores a previously saved session. Returns false if data is invalid or corrupted.
  bool restoreFromJson(
    Map<String, dynamic> data, {
    required GameMode expectedMode,
    LevelConfig? level,
  }) {
    try {
      final rawBoard = data['board'] as List<dynamic>?;
      final rawTray = data['tray'] as List<dynamic>?;
      if (rawBoard == null || rawBoard.length != boardSize || rawTray == null || rawTray.length != 3) {
        return false;
      }

      final restoredBoard = <List<int?>>[];
      for (final rowObj in rawBoard) {
        final rowList = rowObj as List<dynamic>;
        if (rowList.length != boardSize) return false;
        restoredBoard.add(
          rowList.map((cell) => cell is num ? cell.toInt() : null).toList(),
        );
      }

      final restoredTray = <TrayPiece>[];
      for (final pieceObj in rawTray) {
        final map = pieceObj as Map<String, dynamic>;
        final shapeId = map['shapeId'] as String?;
        final shape = kBlockShapes.firstWhere(
          (s) => s.id == shapeId,
          orElse: () => kBlockShapes.first,
        );
        restoredTray.add(
          TrayPiece(
            instanceId: _nextInstanceId++,
            shape: shape,
            colorIndex: (map['colorIndex'] as num?)?.toInt() ?? 0,
            used: (map['used'] as bool?) ?? false,
          ),
        );
      }

      final remaining = restoredTray.where((t) => !t.used).toList();
      if (remaining.isEmpty) return false;

      final restoredBombs = <String, int>{};
      final rawBombs = data['bombs'];
      if (rawBombs is Map) {
        rawBombs.forEach((k, v) {
          if (k is String && v is num && v.toInt() > 0) {
            restoredBombs[k] = v.toInt();
          }
        });
      }

      mode = expectedMode;
      currentLevel = level;
      board = restoredBoard;
      tray = restoredTray;
      bombs = restoredBombs;
      score = (data['score'] as num?)?.toInt() ?? 0;
      linesClearedInRun = (data['linesClearedInRun'] as num?)?.toInt() ?? 0;
      combo = (data['combo'] as num?)?.toInt() ?? 0;
      movesWithoutClear = (data['movesWithoutClear'] as num?)?.toInt() ?? 0;
      blitzMoves = (data['blitzMoves'] as num?)?.toInt() ?? 0;
      bombsDefusedTotal = (data['bombsDefusedTotal'] as num?)?.toInt() ?? 0;
      classicMilestoneAwarded = (data['classicMilestoneAwarded'] as num?)?.toInt() ?? 0;
      achievedNewBestThisRun = (data['achievedNewBestThisRun'] as bool?) ?? false;

      if (remaining.every((t) => !canShapeFitAnywhere(t.shape))) {
        return false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}
