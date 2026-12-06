import 'package:flutter_test/flutter_test.dart';
import 'package:sega25_game/models/enums.dart';
import 'package:sega25_game/providers/game_provider.dart';
import 'package:sega25_game/services/online_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('AI places its pieces and takes its play turn', (tester) async {
    final gp = GameProvider(OnlineService());
    gp.sound.setSoundEnabled(false);
    await gp.startLocalGame(GameMode.singlePlayer,
        difficulty: Difficulty.easy);
    expect(gp.s.phase, Phase.placement);

    // Human round 1.
    gp.placeAt(0);
    gp.placeAt(1);
    expect(gp.aiThinking, isTrue);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 300));

    expect(gp.s.redPlaced, 2);
    expect(gp.s.goldPlaced, 2,
        reason: 'AI must place two pieces on its placement turn');

    // Remaining human rounds until the placement phase ends.
    var guard = 0;
    while (gp.s.phase == Phase.placement && guard < 20) {
      guard++;
      final empties = <int>[];
      for (var i = 0; i < 25; i++) {
        if (i != 12 && gp.s.cells[i] == 0) empties.add(i);
      }
      gp.placeAt(empties[0]);
      gp.placeAt(empties[1]);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 300));
    }

    expect(gp.s.phase, Phase.play);
    expect(gp.s.redPlaced, 12);
    expect(gp.s.goldPlaced, 12);

    // Use a small, deterministic play position. The board produced by the
    // random placement above can leave Gold with zero legal moves, which
    // would make this test flaky for a legitimate reason (a forced pass).
    final cells = List<int>.filled(25, 0);
    cells[6] = 1;
    cells[18] = 1;
    cells[8] = 2;
    cells[20] = 2;
    gp.s.cells = cells;
    gp.s.phase = Phase.play;
    gp.s.turn = Player.red;
    gp.s.selectedIndex = null;
    gp.s.extraCaptureMove = false;
    gp.s.highlightedMoves = <int>[];
    gp.s.gameLog.clear();

    // Human makes one legal move; the AI must answer.
    final logsBefore = gp.s.gameLog.length;
    gp.selectOrMove(6);
    gp.selectOrMove(7);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));

    final newLogs = gp.s.gameLog.skip(logsBefore).join('\n');
    expect(newLogs.contains('الذهبي حرّك'), isTrue,
        reason: 'AI should move in the play phase, logs: $newLogs');
    expect(gp.s.turn, Player.red);
  });
}
