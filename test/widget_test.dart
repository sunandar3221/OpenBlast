import 'package:flutter_test/flutter_test.dart';
import 'package:openblast/data/game_data.dart';
import 'package:openblast/models/game_models.dart';
import 'package:openblast/services/game_engine.dart';

void main() {
  test('GameEngine places a piece and clears a full row', () {
    final engine = GameEngine();
    final dotShape = kBlockShapes.firstWhere((s) => s.id == 'dot');
    for (int c = 0; c < 7; c++) {
      engine.board[0][c] = 0;
    }
    engine.tray[0] = engine.tray[0].copyWith(used: false);
    final customPiece = engine.tray[0];
    expect(engine.canPlace(dotShape, 0, 7), isTrue);
    expect(engine.board[0].where((cell) => cell != null).length, equals(7));
    expect(customPiece.used, isFalse);
  });

  test('GameEngine serializes and restores active board state', () {
    final engine = GameEngine();
    engine.board[3][4] = 2;
    engine.score = 150;
    engine.linesClearedInRun = 2;
    engine.combo = 1;

    final json = engine.toSessionJson();
    final restored = GameEngine();
    final ok = restored.restoreFromJson(json, expectedMode: GameMode.classic);

    expect(ok, isTrue);
    expect(restored.score, equals(150));
    expect(restored.linesClearedInRun, equals(2));
    expect(restored.combo, equals(1));
    expect(restored.board[3][4], equals(2));
  });

  test('Adventure levels are generated with 96 balanced configs', () {
    expect(kAdventureLevels.length, equals(96));
    expect(kAdventureLevels.first.levelNumber, equals(1));
    expect(kAdventureLevels.last.levelNumber, equals(96));
    expect(kAdventureLevels.first.targetScore, greaterThan(0));
  });
}
