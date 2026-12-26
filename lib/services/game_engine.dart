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
class GameEngine {
  static const int boardSize = 8;

  final Random _random = Random();
  late List<List<int?>> board;
  late List<TrayPiece> tray;

  GameMode mode = GameMode.classic;
  LevelConfig? currentLevel;

  int score = 0;
  int linesClearedInRun = 0;
  int combo = 0;
  int movesWithoutClear = 0;
  int _nextInstanceId = 1;
  bool achievedNewBestThisRun = false;

  GameEngine() {
    resetClassic();
  }

  void resetClassic() {
    mode = GameMode.classic;
    currentLevel = null;
    score = 0;
    linesClearedInRun = 0;
    combo = 0;
    movesWithoutClear = 0;
    achievedNewBestThisRun = false;
    board = List.generate(boardSize, (_) => List<int?>.filled(boardSize, null));
    _spawnTray();
  }

  void startAdventureLevel(LevelConfig level) {
    mode = GameMode.adventure;
    currentLevel = level;
    score = 0;
    linesClearedInRun = 0;
    combo = 0;
    movesWithoutClear = 0;
    achievedNewBestThisRun = false;
    board = List.generate(boardSize, (_) => List<int?>.filled(boardSize, null));
    for (final cell in level.presetCells) {
      if (cell.row >= 0 && cell.row < boardSize && cell.col >= 0 && cell.col < boardSize) {
        board[cell.row][cell.col] = cell.colorIndex;
      }
    }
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

    // Check which rows/cols become completely filled with this piece placed.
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

  /// Places [piece] at ([row], [col]), clears completed lines, updates score & combo.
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

    // Clear those cells.
    for (final cell in clearedCells) {
      board[cell.row][cell.col] = null;
    }

    final clearedCount = fullRows.length + fullCols.length;
    int points = piece.shape.cellCount * 2;
    if (clearedCount > 0) {
      combo += 1;
      movesWithoutClear = 0;
      linesClearedInRun += clearedCount;
      // Reward multi-line clears and consecutive combos generously.
      final lineBase = clearedCount * 10 * clearedCount;
      final comboBonus = (combo - 1) * 15 * clearedCount;
      points += lineBase + comboBonus;
    } else {
      movesWithoutClear += 1;
      if (movesWithoutClear >= 3) {
        combo = 0;
      }
    }

    score += points;
    bool isNewBest = false;
    if (score > currentBestScore) {
      isNewBest = true;
      achievedNewBestThisRun = true;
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
      }
    }

    // Check Game Over (no remaining tray piece fits anywhere).
    bool gameOver = false;
    if (!levelComplete) {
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
      clearedCells: clearedCells,
    );
  }

  /// Generates 3 new tray pieces, biasing at least 1 piece to fit the current board.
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

    // Choose a cohesive palette tone for the tray wave (like the reference blue/indigo pieces).
    final waveColor = _random.nextInt(kBlockColors.length);
    final newTray = <TrayPiece>[];

    for (int i = 0; i < 3; i++) {
      BlockShape shape = pickWeighted();
      // Keep board playable by encouraging at least one smaller/fittable shape.
      if (i == 0 && !canShapeFitAnywhere(shape)) {
        final fittable = kBlockShapes.where(canShapeFitAnywhere).toList();
        if (fittable.isNotEmpty) {
          fittable.sort((a, b) => a.cellCount.compareTo(b.cellCount));
          final pool = fittable.take(min(6, fittable.length)).toList();
          shape = pool[_random.nextInt(pool.length)];
        }
      }
      // Subtle color variety per wave (either unified wave color or bright accent).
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

  /// Serializes the active board, tray, and counters to a JSON-safe map.
  Map<String, dynamic> toSessionJson() {
    return {
      'mode': mode.name,
      'levelNumber': currentLevel?.levelNumber,
      'score': score,
      'linesClearedInRun': linesClearedInRun,
      'combo': combo,
      'movesWithoutClear': movesWithoutClear,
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

      // Guard against restoring an already-dead tray
      final remaining = restoredTray.where((t) => !t.used).toList();
      if (remaining.isEmpty) return false;

      mode = expectedMode;
      currentLevel = level;
      board = restoredBoard;
      tray = restoredTray;
      score = (data['score'] as num?)?.toInt() ?? 0;
      linesClearedInRun = (data['linesClearedInRun'] as num?)?.toInt() ?? 0;
      combo = (data['combo'] as num?)?.toInt() ?? 0;
      movesWithoutClear = (data['movesWithoutClear'] as num?)?.toInt() ?? 0;
      achievedNewBestThisRun = (data['achievedNewBestThisRun'] as bool?) ?? false;

      // Ensure at least one remaining piece fits
      if (remaining.every((t) => !canShapeFitAnywhere(t.shape))) {
        return false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}
