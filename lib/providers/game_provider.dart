import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/enums.dart';
import '../models/game_state.dart';
import '../services/online_service.dart';
import '../services/ai_service.dart';
import '../services/sound_service.dart';

class GameProvider extends ChangeNotifier {
  final OnlineService online;
  final SoundService sound = SoundService();
  GameState s = GameState();
  String? roomId;
  StreamSubscription? _sub;
  bool aiThinking = false;
  Difficulty aiDifficulty = Difficulty.medium;
  GameMode mode = GameMode.twoPlayer;
  Player? playerColor;
  late AIService ai;

  static const int middleIndex = 12;
  // Track the last move as from/to indices for UI-only replay support.
  int? lastMoveFromIndex;
  int? lastMoveToIndex;

  GameProvider(this.online) {
    ai = AIService(aiDifficulty);
  }

  void setMode(GameMode m, {Difficulty? difficulty}) {
    mode = m;
    if (difficulty != null) aiDifficulty = difficulty;
    ai = AIService(difficulty ?? Difficulty.medium);
    if (mode != GameMode.online) playerColor = null;
    notifyListeners();
  }

  Future<void> newLocalGame() async {
    s = GameState();
    roomId = null;
    playerColor = null;
    await _cancelStream();
    notifyListeners();
  }

  Future<String> createOnlineRoom() async {
    s = GameState();
    roomId = await online.createRoom(s);
    playerColor = Player.red;
    await _subscribe(roomId!);
    notifyListeners();
    return roomId!;
  }

  Future<void> joinOnlineRoom(String id) async {
    roomId = id;
    playerColor = Player.gold;
    await _subscribe(id);
    notifyListeners();
  }

  Future<void> _subscribe(String id) async {
    await _cancelStream();
    _sub = online.joinRoomStream(id).listen((remote) {
      // Preserve local changes that haven't been synced yet by only updating
      // if the remote state is actually different or more recent
      if (s.gameLog.length < remote.gameLog.length) {
        s = remote;
      } else {
        // Update only specific fields that came from other players
        s.cells = remote.cells;
        s.phase = remote.phase;
        s.turn = remote.turn;
        s.redPlaced = remote.redPlaced;
        s.goldPlaced = remote.goldPlaced;
        s.gameLog = remote.gameLog;
        s.highlightedMoves = remote.highlightedMoves;
        s.selectedIndex = remote.selectedIndex;
        s.lastMovedIndex = remote.lastMovedIndex;
        s.redWon = remote.redWon;
        s.goldWon = remote.goldWon;
        s.redScore = remote.redScore;
        s.goldScore = remote.goldScore;
        s.extraCaptureMove = remote.extraCaptureMove;
        s.placementStepForTurn = remote.placementStepForTurn;
      }
      notifyListeners();
    });
  }

  Future<void> _cancelStream() async {
    await _sub?.cancel();
    _sub = null;
  }

  int _playerValue(Player p) => p == Player.red ? 1 : 2;

  bool get canPlace => s.phase == Phase.placement;
  bool get canPlay => s.phase == Phase.play;

  List<int> neighbors(int idx) {
    final list = <int>[];
    final x = idx % 5, y = idx ~/ 5;
    if (x > 0) list.add(idx - 1);
    if (x < 4) list.add(idx + 1);
    if (y > 0) list.add(idx - 5);
    if (y < 4) list.add(idx + 5);
    return list;
  }

  bool isOrthogonalNeighbor(int a, int b) {
    final ax = a % 5, ay = a ~/ 5;
    final bx = b % 5, by = b ~/ 5;
    final dx = (ax - bx).abs();
    final dy = (ay - by).abs();
    return (dx + dy) == 1;
  }

  void addLog(String msg) {
    s.gameLog.add('${s.gameLog.length + 1}. $msg');
  }

  void _commit() {
    if (roomId != null) {
      online.pushState(roomId!, s);
    }
    notifyListeners();
  }

  // Placement: two pieces per turn, center locked
  void placeAt(int idx) {
    if (!canPlace) {
      return;
    }
    // Online check: prevent moving if it's not your turn
    if (playerColor != null && s.turn != playerColor) {
      return;
    }
    if (s.cells[idx] != 0 || idx == middleIndex) {
      return;
    }
    final v = _playerValue(s.turn);
    s.cells[idx] = v;
    if (s.turn == Player.red) {
      s.redPlaced++;
    } else {
      s.goldPlaced++;
    }
    s.placementStepForTurn++;
    addLog(
        '${s.turn == Player.red ? 'الأحمر' : 'الذهبي'} وضع قطعة في ${idx + 1}');
    if (s.placementStepForTurn >= 2) {
      s.placementStepForTurn = 0;
      s.turn = s.turn == Player.red ? Player.gold : Player.red;
    }
    if (s.redPlaced >= 12 && s.goldPlaced >= 12) {
      s.phase = Phase.play;
      addLog('انتهت مرحلة التوزيع - بدأت مرحلة اللعب');
      ensureTurnHasMoveOrPass();
    }
    // record placement as a last-move for replay (from = -1)
    lastMoveFromIndex = -1;
    lastMoveToIndex = idx;
    sound.playPlace();
    _commit();
    if (mode == GameMode.singlePlayer && s.turn == Player.gold) {
      _makeAITurn();
    }
  }

  List<int> capturesAfterMove(List<int> cells, int idx, int myVal) {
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

  bool hasFurtherCapture(List<int> cells, int idx, int myVal) {
    for (final to in neighbors(idx)) {
      if (cells[to] != 0) continue;
      final tmp = List<int>.from(cells);
      tmp[to] = myVal;
      tmp[idx] = 0;
      final caps = capturesAfterMove(tmp, to, myVal);
      if (caps.isNotEmpty) return true;
    }
    return false;
  }

  void selectOrMove(int idx) {
    // Online check: prevent moving if it's not your turn
    if (playerColor != null && s.turn != playerColor) {
      return;
    }

    final myVal = _playerValue(s.turn);
    if (s.extraCaptureMove) {
      if (s.lastMovedIndex == null) {
        return;
      }
      s.selectedIndex ??= s.lastMovedIndex;
      if (s.selectedIndex != s.lastMovedIndex) {
        return;
      }
      if (!isOrthogonalNeighbor(s.selectedIndex!, idx) || s.cells[idx] != 0) {
        return;
      }
      _applyMove(from: s.selectedIndex!, to: idx, myVal: myVal);
      return;
    }

    if (s.selectedIndex == null) {
      if (s.cells[idx] == myVal) {
        s.selectedIndex = idx;
        s.highlightedMoves =
            neighbors(idx).where((n) => s.cells[n] == 0).toList();
        _commit();
      }
      return;
    }

    if (s.cells[idx] == myVal) {
      s.selectedIndex = idx;
      s.highlightedMoves =
          neighbors(idx).where((n) => s.cells[n] == 0).toList();
      _commit();
      return;
    }

    final from = s.selectedIndex!;
    if (!isOrthogonalNeighbor(from, idx) || s.cells[idx] != 0) return;
    _applyMove(from: from, to: idx, myVal: myVal);
  }

  void _applyMove({required int from, required int to, required int myVal}) {
    final cells = List<int>.from(s.cells);
    cells[to] = myVal;
    cells[from] = 0;
    final caps = capturesAfterMove(cells, to, myVal);
    for (final c in caps) {
      cells[c] = 0;
    }

    final enemyVal = myVal == 1 ? 2 : 1;
    final enemyCount = cells.where((v) => v == enemyVal).length;
    s.cells = cells;
    s.highlightedMoves.clear();

    // record last move for UI replay
    lastMoveFromIndex = from;
    lastMoveToIndex = to;

    // Play sound effects
    if (caps.isNotEmpty) {
      sound.playCapture();
    } else {
      sound.playMove();
    }

    var phase = s.phase;
    var redWon = s.redWon, goldWon = s.goldWon;
    if (enemyCount == 0) {
      phase = Phase.ended;
      if (myVal == 1) {
        redWon = true;
        s.redScore++;
      } else {
        goldWon = true;
        s.goldScore++;
      }
      sound.playGameOver();
    }

    final extra = caps.isNotEmpty && hasFurtherCapture(cells, to, myVal);
    s.selectedIndex = extra ? to : null;
    s.lastMovedIndex = extra ? to : null;
    s.extraCaptureMove = extra;
    if (extra) {
      // Highlight only the follow-up capture options for clarity.
      s.highlightedMoves = neighbors(to)
          .where((n) => s.cells[n] == 0)
          .where((n) =>
              capturesAfterMove(List<int>.from(s.cells), n, myVal).isNotEmpty)
          .toList();
    }
    s.phase = phase;
    s.redWon = redWon;
    s.goldWon = goldWon;
    addLog(
        '${s.turn == Player.red ? 'الأحمر' : 'الذهبي'} حرّك من ${from + 1} إلى ${to + 1}${caps.isNotEmpty ? ' وأكل ${caps.length}' : ''}');

    if (!extra && phase != Phase.ended) {
      s.turn = s.turn == Player.red ? Player.gold : Player.red;
    }
    _commit();
    if (mode == GameMode.singlePlayer && s.turn == Player.gold && !extra) {
      _makeAITurn();
    }
  }

  bool hasAnyMove(Player p) {
    final v = _playerValue(p);
    for (int i = 0; i < 25; i++) {
      if (s.cells[i] == v) {
        for (final n in neighbors(i)) {
          if (s.cells[n] == 0) return true;
        }
      }
    }
    return false;
  }

  void ensureTurnHasMoveOrPass() {
    if (s.phase != Phase.play) return;
    if (hasAnyMove(s.turn)) return;
    final other = s.turn == Player.red ? Player.gold : Player.red;
    if (hasAnyMove(other)) {
      s.turn = other;
      s.selectedIndex = null;
      s.lastMovedIndex = null;
      s.extraCaptureMove = false;
      s.highlightedMoves.clear();
      sound.playTurnChange();
      addLog('تم تمرير الدور (لا توجد حركات متاحة)');
      _commit();
    } else {
      final redCount = s.cells.where((v) => v == 1).length;
      final goldCount = s.cells.where((v) => v == 2).length;
      s.phase = Phase.ended;
      s.redWon = redCount > goldCount;
      s.goldWon = goldCount > redCount;
      sound.playGameOver();
      addLog(s.redWon == s.goldWon
          ? 'انتهت المباراة بتعادل'
          : 'انتصار لـ${s.redWon ? 'الأحمر' : 'الذهبي'}');
      _commit();
    }
  }

  void _makeAITurn() async {
    if (s.phase == Phase.ended) return; // Safety check

    aiThinking = true;
    notifyListeners();

    // Increase delay to make AI move slower for player to notice
    await Future.delayed(Duration(milliseconds: ai.thinkingMs() + 1000));

    aiThinking = false;

    if (s.phase == Phase.placement) {
      final idx = ai.pickPlacement(s.cells);
      if (idx != null) {
        placeAt(idx);
      }
    } else if (s.phase == Phase.play) {
      // Get all possible moves for AI (player 2)
      final possibleMoves = <Map<String, int>>[];

      for (int i = 0; i < 25; i++) {
        if (s.cells[i] == 2) {
          // AI pieces
          for (final neighbor in neighbors(i)) {
            if (s.cells[neighbor] == 0) {
              possibleMoves.add({'from': i, 'to': neighbor});
            }
          }
        }
      }

      if (possibleMoves.isNotEmpty) {
        // Use AI to pick the best move
        final bestTo = ai.pickMove(s.cells);

        if (bestTo != null) {
          // Find a piece that can move to bestTo
          Map<String, int>? selectedMove;
          for (final move in possibleMoves) {
            if (move['to'] == bestTo) {
              selectedMove = move;
              break;
            }
          }

          // If no piece can move to bestTo, pick any valid move
          selectedMove ??= possibleMoves.first;

          // Execute the move
          final from = selectedMove['from']!;
          final to = selectedMove['to']!;

          s.selectedIndex = from;
          s.highlightedMoves =
              neighbors(from).where((n) => s.cells[n] == 0).toList();
          _commit();

          selectOrMove(to);

          // Handle extra capture moves
          while (s.extraCaptureMove && s.lastMovedIndex != null) {
            final current = s.lastMovedIndex!;
            final possibleCaptures =
                neighbors(current).where((n) => s.cells[n] == 0).toList();

            if (possibleCaptures.isEmpty) break;

            // Pick the best capture move or random
            final nextTo =
                possibleCaptures[Random().nextInt(possibleCaptures.length)];
            selectOrMove(nextTo);
          }
        } else {
          // AI couldn't find a good move, pick random
          final randomMove =
              possibleMoves[Random().nextInt(possibleMoves.length)];
          final from = randomMove['from']!;
          final to = randomMove['to']!;

          s.selectedIndex = from;
          s.highlightedMoves =
              neighbors(from).where((n) => s.cells[n] == 0).toList();
          _commit();
          selectOrMove(to);
        }
      } else {
        // No moves available, ensure turn passes
        ensureTurnHasMoveOrPass();
      }
    }

    notifyListeners();
  }

  /// Ask the AI to reply to the last move if possible.
  /// This is primarily useful in single-player mode to let the AI immediately
  /// respond to the opponent's last move on demand. If there's no last move
  /// or no valid reply, this will add a small log message.
  Future<void> replyToLastMove() async {
    if (s.lastMovedIndex == null) {
      addLog('لا توجد حركة سابقة للرد عليها');
      _commit();
      return;
    }

    // Only allow reply in play phase
    if (s.phase != Phase.play) {
      addLog('الرد ممكن فقط أثناء مرحلة اللعب');
      _commit();
      return;
    }

    // If AI is already thinking, ignore
    if (aiThinking) return;

    // We'll attempt to make the AI play as the opposite player of the one who
    // made the last move. If last move was by player X, AI will act as the
    // other player.
    aiThinking = true;
    notifyListeners();

    await Future.delayed(Duration(milliseconds: ai.thinkingMs()));

    // Build all possible replies for AI (opposite of the player who moved last)
    // The AI should act as the player whose turn it currently is
    final aiVal = _playerValue(s.turn);

    // Gather possible moves for AI pieces
    final possibleMoves = <Map<String, int>>[];
    for (int i = 0; i < 25; i++) {
      if (s.cells[i] == aiVal) {
        for (final n in neighbors(i)) {
          if (s.cells[n] == 0) possibleMoves.add({'from': i, 'to': n});
        }
      }
    }

    if (possibleMoves.isEmpty) {
      addLog('الذكاء الاصطناعي: لا توجد حركة للرد');
      aiThinking = false;
      _commit();
      return;
    }

    // Prefer using the AI to pick a destination, fallback to random
    final bestTo = ai.pickMove(s.cells);
    Map<String, int>? selectedMove;
    if (bestTo != null) {
      for (final m in possibleMoves) {
        if (m['to'] == bestTo) {
          selectedMove = m;
          break;
        }
      }
    }
    selectedMove ??= possibleMoves[Random().nextInt(possibleMoves.length)];

    // Execute the move
    final from = selectedMove['from']!;
    final to = selectedMove['to']!;

    s.selectedIndex = from;
    s.highlightedMoves = neighbors(from).where((n) => s.cells[n] == 0).toList();
    _commit();

    selectOrMove(to);

    aiThinking = false;
    notifyListeners();
  }

  // Request a visual-only replay of the last move. This does not change game
  // state; it simply increments a counter that the UI can watch to play a
  // transient animation (ghost piece moving from -> to). Useful for the
  // Replay button in the UI.
  int _replayCounter = 0;
  int get replayCounter => _replayCounter;

  void requestReplayLastMove() {
    if (s.lastMovedIndex == null) {
      addLog('لا توجد حركة سابقة لإعادة عرضها');
      _commit();
      return;
    }
    _replayCounter++;
    notifyListeners();
  }
}
