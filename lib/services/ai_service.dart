import 'dart:math';
import 'package:flutter/foundation.dart';
import '../domain/board_utils.dart';
import '../domain/game_constants.dart';
import '../models/enums.dart';

class AIService {
  final Difficulty difficulty;
  final Random _rng = Random();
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

  int timeBudgetMs() {
    switch (difficulty) {
      case Difficulty.easy:
        return 180;
      case Difficulty.medium:
        return 500;
      case Difficulty.hard:
        return 900;
      case Difficulty.expert:
        return 1400;
    }
  }

  int _maxDepth() {
    switch (difficulty) {
      case Difficulty.easy:
        return 2;
      case Difficulty.medium:
        return 3;
      case Difficulty.hard:
        return 4;
      case Difficulty.expert:
        return 5;
    }
  }

  int? pickPlacement(List<int> cells) {
    final available = <int>[];
    for (int i = 0; i < GameConstants.cellCount; i++) {
      if (i != GameConstants.middleIndex && cells[i] == 0) available.add(i);
    }
    if (available.isEmpty) return null;
    if (difficulty == Difficulty.easy) {
      return available[_rng.nextInt(available.length)];
    }
    // Prefer contesting cells around center, avoid easily sandwiched pairs
    final centerPrefs = [6, 7, 8, 11, 13, 16, 17, 18];
    final centerAvail = centerPrefs.where(available.contains).toList();
    if (centerAvail.isNotEmpty && _rng.nextDouble() < 0.6) {
      return centerAvail[_rng.nextInt(centerAvail.length)];
    }
    final corners =
        GameConstants.cornerIndices.where(available.contains).toList();
    if (corners.isNotEmpty && _rng.nextDouble() < 0.35) {
      return corners[_rng.nextInt(corners.length)];
    }
    return available[_rng.nextInt(available.length)];
  }

  /// Synchronous fallback (used in tests & harness without isolate).
  int? pickMove(List<int> cells) {
    final encoded = pickMoveEncoded(cells);
    return encoded == null ? null : encoded % 100;
  }

  /// Synchronous search that preserves both source and destination.
  /// Encoding: `from * 100 + to`.
  int? pickMoveEncoded(List<int> cells) {
    // Easy: pick among top-3 instead of fully random — beats "trivially easy" bug
    if (difficulty == Difficulty.easy) {
      final ranked = _rankedMoves(cells, 2);
      if (ranked.isEmpty) return null;
      final top = ranked.take(3).toList();
      // 70% pick best, 30% pick random among top-3
      if (_rng.nextDouble() < 0.7) return ranked.first;
      return top[_rng.nextInt(top.length)];
    }
    final depth = _maxDepth();
    final result = _minimax(cells, depth, true, -1000000, 1000000, null);
    return result['move'] as int?;
  }

  /// Isolate-backed, time-budgeted search. Returns `from * 100 + to`.
  Future<int?> pickMoveEncodedAsync(List<int> cells) async {
    final budget = timeBudgetMs();
    // Fast path for easy — no isolate needed
    if (difficulty == Difficulty.easy) return pickMoveEncoded(cells);
    try {
      final req = _AiIsolateRequest(
          cells: List<int>.from(cells),
          difficulty: difficulty,
          budgetMs: budget);
      final result = await compute(_searchIsolateEntry, req)
          .timeout(Duration(milliseconds: budget + 300));
      final encoded = result.bestMove;
      if (encoded != null) {
        // Safety: verify the exact from/to pair is legal.
        final to = encoded % 100;
        final from = encoded ~/ 100;
        if (from >= 0 &&
            from < GameConstants.cellCount &&
            to >= 0 &&
            to < GameConstants.cellCount &&
            cells[from] == 2 &&
            cells[to] == 0 &&
            BoardUtils.isOrthogonalNeighbor(from, to)) {
          return encoded;
        }
      }
      return _greedyEncoded(cells);
    } catch (_) {
      // Never fall back to an unbounded synchronous minimax on the UI isolate.
      return _greedyEncoded(cells);
    }
  }

  /// Backwards-compatible destination-only API.
  Future<int?> pickMoveAsync(List<int> cells) async {
    final encoded = await pickMoveEncodedAsync(cells);
    return encoded == null ? null : encoded % 100;
  }

  int? _greedyEncoded(List<int> cells) {
    final ranked = _rankedMoves(cells, 2);
    return ranked.isEmpty ? null : ranked.first;
  }

  // For harness: run sync but with budget depth — deterministic
  int? pickMoveForHarness(List<int> cells) => pickMove(cells);

  List<int> _rankedMoves(List<int> cells, int myVal) {
    final moves = _allMoves(cells, myVal);
    if (moves.isEmpty) return moves;
    // Score by immediate capture count + mobility
    moves.sort((a, b) {
      final aCaps = BoardUtils.capturesAfterMove(
              BoardUtils.simulateMove(cells, a ~/ 100, a % 100, myVal),
              a % 100,
              myVal)
          .length;
      final bCaps = BoardUtils.capturesAfterMove(
              BoardUtils.simulateMove(cells, b ~/ 100, b % 100, myVal),
              b % 100,
              myVal)
          .length;
      if (aCaps != bCaps) return bCaps.compareTo(aCaps);
      return 0;
    });
    return moves;
  }

  List<int> _allMoves(List<int> cells, int myVal) {
    final out = <int>[];
    for (int i = 0; i < GameConstants.cellCount; i++) {
      if (cells[i] == myVal) {
        for (final to in BoardUtils.neighbors(i)) {
          if (cells[to] == 0) out.add(i * 100 + to);
        }
      }
    }
    return out;
  }

  Map<String, dynamic> _minimax(List<int> cells, int depth, bool maximizing,
      int alpha, int beta, DateTime? deadline) {
    if (deadline != null && DateTime.now().isAfter(deadline)) {
      return {'score': _evaluateBoard(cells), 'move': null};
    }
    final aiPieces = BoardUtils.countPieces(cells, 2);
    final playerPieces = BoardUtils.countPieces(cells, 1);
    if (aiPieces == 0) return {'score': -100000, 'move': null};
    if (playerPieces == 0) return {'score': 100000, 'move': null};
    if (depth == 0) return {'score': _evaluateBoard(cells), 'move': null};

    final myVal = maximizing ? 2 : 1;
    final moves = _allMoves(cells, myVal);
    if (moves.isEmpty) {
      // A blocked player passes when the opponent can still move.
      final otherMoves = _allMoves(cells, maximizing ? 1 : 2);
      if (otherMoves.isNotEmpty) {
        return _minimax(
            cells, depth - 1, !maximizing, alpha, beta, deadline);
      }
      return {'score': _evaluateBoard(cells), 'move': null};
    }

    moves.sort((a, b) {
      final aCaps = BoardUtils.capturesAfterMove(
              BoardUtils.simulateMove(cells, a ~/ 100, a % 100, myVal),
              a % 100,
              myVal)
          .length;
      final bCaps = BoardUtils.capturesAfterMove(
              BoardUtils.simulateMove(cells, b ~/ 100, b % 100, myVal),
              b % 100,
              myVal)
          .length;
      return bCaps.compareTo(aCaps);
    });

    if (maximizing) {
      int maxEval = -1000000;
      int? bestMove;
      for (final enc in moves) {
        if (deadline != null && DateTime.now().isAfter(deadline)) break;
        final from = enc ~/ 100;
        final to = enc % 100;
        final newCells = BoardUtils.simulateMove(cells, from, to, myVal);
        final res = _minimax(newCells, depth - 1, false, alpha, beta, deadline);
        final eval = res['score'] as int;
        if (eval > maxEval) {
          maxEval = eval;
          bestMove = enc;
        }
        alpha = max(alpha, eval);
        if (beta <= alpha) break;
      }
      return {'score': maxEval, 'move': bestMove};
    } else {
      int minEval = 1000000;
      int? bestMove;
      for (final enc in moves) {
        if (deadline != null && DateTime.now().isAfter(deadline)) break;
        final from = enc ~/ 100;
        final to = enc % 100;
        final newCells = BoardUtils.simulateMove(cells, from, to, myVal);
        final res = _minimax(newCells, depth - 1, true, alpha, beta, deadline);
        final eval = res['score'] as int;
        if (eval < minEval) {
          minEval = eval;
          bestMove = enc;
        }
        beta = min(beta, eval);
        if (beta <= alpha) break;
      }
      return {'score': minEval, 'move': bestMove};
    }
  }

  int _evaluateBoard(List<int> cells) {
    int score = 0;
    const center = GameConstants.centerIndices;
    const corners = GameConstants.cornerIndices;
    for (int i = 0; i < GameConstants.cellCount; i++) {
      final v = cells[i];
      if (v == 2) {
        score += 10;
        if (center.contains(i)) score += 6;
        if (corners.contains(i)) score -= 3;
        final mob = BoardUtils.neighbors(i).where((n) => cells[n] == 0).length;
        score += mob; // mobility
        score += BoardUtils.capturesAfterMove(cells, i, 2).length * 8;
        // vulnerability: penalize if one enemy move could sandwich this piece
        if (_isVulnerable(cells, i, 2)) score -= 7;
      } else if (v == 1) {
        score -= 10;
        if (center.contains(i)) score -= 6;
        if (corners.contains(i)) score += 3;
        final mob = BoardUtils.neighbors(i).where((n) => cells[n] == 0).length;
        score -= mob;
        if (_isVulnerable(cells, i, 1)) score += 7;
      }
    }
    score +=
        (BoardUtils.countPieces(cells, 2) - BoardUtils.countPieces(cells, 1)) *
            6; // material dominant
    // chain bonus: extra if a move would enable chain
    return score;
  }

  bool _isVulnerable(List<int> cells, int idx, int myVal) {
    // A piece is vulnerable if an adjacent enemy could move to sandwich it:
    // enemy at a, empty b beyond enemy, and friendly beyond that? Simplified: adjacent enemy count with empty opposite.
    final enemy = myVal == 1 ? 2 : 1;
    final x = idx % 5, y = idx ~/ 5;
    final dirs = [
      if (x > 0 && x < 4) [idx - 1, idx + 1],
      if (y > 0 && y < 4) [idx - 5, idx + 5],
    ];
    for (final pair in dirs) {
      final a = pair[0], b = pair[1];
      if ((cells[a] == enemy && cells[b] == 0) ||
          (cells[b] == enemy && cells[a] == 0)) {
        // Check if enemy could fill the empty to close
        return true;
      }
    }
    // also check one-away sandwich line: enemy at +1, empty at +2 where mover could land beyond?
    // Keep cheap.
    return false;
  }
}

// Isolate entry
class _AiIsolateRequest {
  final List<int> cells;
  final Difficulty difficulty;
  final int budgetMs;
  const _AiIsolateRequest(
      {required this.cells, required this.difficulty, required this.budgetMs});
}

class _AiIsolateResult {
  final int? bestMove;
  final int score;
  const _AiIsolateResult(this.bestMove, this.score);
}

_AiIsolateResult _searchIsolateEntry(_AiIsolateRequest req) {
  final ai = AIService(req.difficulty);
  final deadline = DateTime.now().add(Duration(milliseconds: req.budgetMs));
  int? bestMove;
  int bestScore = -1000000;
  // Iterative deepening within budget
  final maxDepth = ai._maxDepth();
  for (int d = 1; d <= maxDepth; d++) {
    if (DateTime.now().isAfter(deadline)) break;
    final res = ai._minimax(
        List<int>.from(req.cells), d, true, -1000000, 1000000, deadline);
    final mv = res['move'] as int?;
    if (mv != null) {
      bestMove = mv;
      bestScore = res['score'] as int;
    } else if (d == 1) {
      // no move found at depth 1 -> no legal moves
      break;
    }
    // if time nearly up, stop
    if (deadline.difference(DateTime.now()).inMilliseconds < 20) break;
  }
  // Fallback to sync pick if nothing found
  bestMove ??= AIService(req.difficulty)._rankedMoves(req.cells, 2).firstOrNull;
  return _AiIsolateResult(bestMove, bestScore);
}

extension _FirstOrNull<E> on List<E> {
  E? get firstOrNull => isEmpty ? null : first;
}
