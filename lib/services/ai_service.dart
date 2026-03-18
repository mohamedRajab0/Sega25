import 'dart:math';
import '../models/enums.dart';

class AIService {
  final Difficulty difficulty;
  AIService(this.difficulty);

  int thinkingMs() {
    switch (difficulty) {
      case Difficulty.easy:
        return 400;
      case Difficulty.medium:
        return 900;
      case Difficulty.hard:
        return 1400;
      case Difficulty.expert:
        return 1800;
    }
  }

  int? pickPlacement(List<int> cells) {
    const middleIndex = 12;
    final available = <int>[];
    for (int i = 0; i < 25; i++) {
      if (i != middleIndex && cells[i] == 0) {
        available.add(i);
      }
    }
    if (available.isEmpty) return null;
    // prefer corners, otherwise random
    final corners = [0, 4, 20, 24];
    final availableCorners =
        corners.where((c) => available.contains(c)).toList();
    if (availableCorners.isNotEmpty) {
      return availableCorners[Random().nextInt(availableCorners.length)];
    }
    return available[Random().nextInt(available.length)];
  }

  int? pickMove(List<int> cells) {
    // Use minimax to find the best move with depth based on difficulty
    int depth;
    switch (difficulty) {
      case Difficulty.easy:
        depth = 3;
        break;
      case Difficulty.medium:
        depth = 4;
        break;
      case Difficulty.hard:
        depth = 5;
        break;
      case Difficulty.expert:
        depth = 6;
        break;
    }
    final result = _minimax(cells, depth, true);
    final encoded = result['move'] as int?;
    if (encoded == null) return null;
    // decode: encoded = from*100 + to
    final to = encoded % 100;
    return to;
  }

  // Returns {'score': int, 'move': int?} where move is encoded as from*100 + to
  Map<String, dynamic> _minimax(
      List<int> cells, int depth, bool maximizingPlayer) {
    // Terminal: one side has no pieces
    final aiPieces = cells.where((p) => p == 2).length;
    final playerPieces = cells.where((p) => p == 1).length;
    if (aiPieces == 0) return {'score': -100000, 'move': null};
    if (playerPieces == 0) return {'score': 100000, 'move': null};

    if (depth == 0) {
      return {'score': _evaluateBoard(cells), 'move': null};
    }

    final myVal = maximizingPlayer ? 2 : 1;
    final pieces = <int>[];
    for (int i = 0; i < 25; i++) {
      if (cells[i] == myVal) pieces.add(i);
    }

    if (pieces.isEmpty) {
      return {'score': maximizingPlayer ? -100000 : 100000, 'move': null};
    }

    if (maximizingPlayer) {
      int maxEval = -100000;
      int? bestMove;
      for (final piece in pieces) {
        final neighbors = _neighbors(piece);
        for (final to in neighbors) {
          if (cells[to] == 0) {
            final newCells = _simulateMove(cells, piece, to, myVal);
            final res = _minimax(newCells, depth - 1, false);
            final eval = res['score'] as int;
            if (eval > maxEval) {
              maxEval = eval;
              bestMove = piece * 100 + to;
            }
          }
        }
      }
      return {'score': maxEval, 'move': bestMove};
    } else {
      int minEval = 100000;
      int? bestMove;
      for (final piece in pieces) {
        final neighbors = _neighbors(piece);
        for (final to in neighbors) {
          if (cells[to] == 0) {
            final newCells = _simulateMove(cells, piece, to, myVal);
            final res = _minimax(newCells, depth - 1, true);
            final eval = res['score'] as int;
            if (eval < minEval) {
              minEval = eval;
              bestMove = piece * 100 + to;
            }
          }
        }
      }
      return {'score': minEval, 'move': bestMove};
    }
  }

  List<int> _simulateMove(List<int> cells, int from, int to, int myVal) {
    final newCells = List<int>.from(cells);
    newCells[to] = myVal;
    newCells[from] = 0;
    // Simulate captures
    final caps = _capturesAfterMove(newCells, to, myVal);
    for (final c in caps) {
      newCells[c] = 0;
    }
    return newCells;
  }

  List<int> _capturesAfterMove(List<int> cells, int idx, int myVal) {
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

  int _evaluateBoard(List<int> cells) {
    int score = 0;
    const centerIndices = [6, 7, 8, 11, 12, 13, 16, 17, 18]; // central 3x3
    const cornerIndices = [0, 4, 20, 24];
    for (int i = 0; i < 25; i++) {
      if (cells[i] == 2) {
        // AI pieces
        score += 10;
        if (centerIndices.contains(i)) score += 5;
        if (cornerIndices.contains(i)) score -= 3; // corners less valuable
      } else if (cells[i] == 1) {
        // Player pieces
        score -= 10;
        if (centerIndices.contains(i)) score -= 5;
        if (cornerIndices.contains(i)) score += 3;
      }
    }
    return score;
  }

  List<int> _neighbors(int idx) {
    final list = <int>[];
    final x = idx % 5, y = idx ~/ 5;
    if (x > 0) list.add(idx - 1);
    if (x < 4) list.add(idx + 1);
    if (y > 0) list.add(idx - 5);
    if (y < 4) list.add(idx + 5);
    return list;
  }
}
