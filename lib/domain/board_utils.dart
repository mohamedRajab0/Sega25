import 'game_constants.dart';

/// Pure, deterministic board utilities. No Flutter, no side-effects.
class BoardUtils {
  static List<int> neighbors(int idx) {
    final list = <int>[];
    final x = idx % GameConstants.boardSize;
    final y = idx ~/ GameConstants.boardSize;
    if (x > 0) list.add(idx - 1);
    if (x < 4) list.add(idx + 1);
    if (y > 0) list.add(idx - GameConstants.boardSize);
    if (y < 4) list.add(idx + GameConstants.boardSize);
    return list;
  }

  static bool isOrthogonalNeighbor(int a, int b) {
    final ax = a % 5, ay = a ~/ 5;
    final bx = b % 5, by = b ~/ 5;
    final dx = (ax - bx).abs();
    final dy = (ay - by).abs();
    return (dx + dy) == 1;
  }

  static int playerValue(int player) =>
      player; // 1=red, 2=gold encoded as value

  /// Custodial capture: enemy sandwiched between two of my pieces in straight line.
  static List<int> capturesAfterMove(List<int> cells, int idx, int myVal) {
    final res = <int>[];
    final x = idx % 5, y = idx ~/ 5;
    final enemy = myVal == 1 ? 2 : 1;
    if (x <= 2) {
      final a = idx + 1;
      final b = idx + 2;
      if (cells[a] == enemy && cells[b] == myVal) res.add(a);
    }
    if (x >= 2) {
      final a = idx - 1;
      final b = idx - 2;
      if (cells[a] == enemy && cells[b] == myVal) res.add(a);
    }
    if (y <= 2) {
      final a = idx + 5;
      final b = idx + 10;
      if (cells[a] == enemy && cells[b] == myVal) res.add(a);
    }
    if (y >= 2) {
      final a = idx - 5;
      final b = idx - 10;
      if (cells[a] == enemy && cells[b] == myVal) res.add(a);
    }
    return res;
  }

  static bool hasFurtherCapture(List<int> cells, int idx, int myVal) {
    for (final to in neighbors(idx)) {
      if (cells[to] != 0) continue;
      final tmp = List<int>.from(cells);
      tmp[to] = myVal;
      tmp[idx] = 0;
      if (capturesAfterMove(tmp, to, myVal).isNotEmpty) return true;
    }
    return false;
  }

  static List<int> simulateMove(List<int> cells, int from, int to, int myVal) {
    final newCells = List<int>.from(cells);
    newCells[to] = myVal;
    newCells[from] = 0;
    final caps = capturesAfterMove(newCells, to, myVal);
    for (final c in caps) {
      newCells[c] = 0;
    }
    return newCells;
  }

  static bool hasAnyMove(List<int> cells, int playerVal) {
    for (int i = 0; i < 25; i++) {
      if (cells[i] == playerVal) {
        for (final n in neighbors(i)) {
          if (cells[n] == 0) {
            return true;
          }
        }
      }
    }
    return false;
  }

  static int countPieces(List<int> cells, int val) =>
      cells.where((v) => v == val).length;
}
