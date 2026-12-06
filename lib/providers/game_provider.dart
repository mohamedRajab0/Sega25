import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../domain/board_utils.dart';
import '../domain/game_constants.dart';
import '../models/enums.dart';
import '../models/game_state.dart';
import '../models/chat_message.dart';
import '../services/online_service.dart';
import '../services/ai_service.dart';
import '../services/chat_service.dart';
import '../services/sound_service.dart';

enum QuickMatchOutcome { joined, created }

class GameProvider extends ChangeNotifier with WidgetsBindingObserver {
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

  /// Identity used by the online room and the in-match chat.
  String? playerId;
  String? playerName;

  /// Latest room document (presence, status, players).
  RoomInfo? roomInfo;
  Timer? _presenceTimer;
  Timer? _resyncTimer;
  bool _disposed = false;
  DateTime? _lastOpponentSeenAt;
  DateTime? _opponentSeenLocal;

  /// Latest room chat, used for unread badges and message notifications.
  final ChatService _chat = ChatService();
  StreamSubscription<List<ChatMessage>>? _chatSub;
  String? _chatRoomId;
  String? _lastChatMessageId;
  bool _chatReady = false;
  int unreadChat = 0;
  bool chatOpen = false;
  Future<void> _writeQueue = Future<void>.value();
  int _writeEpoch = 0;

  static const int middleIndex = GameConstants.middleIndex;
  // Track the last move as from/to indices for UI-only replay support.
  int? lastMoveFromIndex;
  int? lastMoveToIndex;
  int _aiTurnId = 0; // increments to cancel stale AI turns
  bool _aiWantsAnotherTurn = false;

  bool get isOnline => mode == GameMode.online;
  bool get isHost => isOnline && playerColor == Player.red;
  bool get roomWaiting => isOnline && (roomInfo?.isWaiting ?? true);
  // A finished match must keep showing the board (and the result dialog)
  // instead of falling back to the waiting-room gate.
  bool get roomPlaying =>
      !isOnline ||
      (roomInfo?.isPlaying ?? false) ||
      (roomInfo?.isFinished ?? false);
  bool get roomAbandoned => isOnline && (roomInfo?.isAbandoned ?? false);
  bool get roomFinished =>
      isOnline && (roomInfo?.isFinished ?? false);
  bool get roomIsPublic => isOnline && (roomInfo?.isPublic ?? false);
  bool get opponentOnline {
    if (!isOnline || roomInfo == null) return false;
    return isHost ? roomInfo!.guestOnline : roomInfo!.hostOnline;
  }

  /// True when the opponent has stopped sending heartbeats for a while.
  ///
  /// Timers are throttled in background tabs, so the threshold is generous;
  /// this is a notice, never a forfeit.
  bool get opponentDisconnected {
    if (!isOnline || roomInfo == null) return false;
    if (!roomPlaying || roomAbandoned || roomFinished) return false;
    final seen = _lastOpponentSeenAt;
    final local = _opponentSeenLocal;
    if (seen == null || local == null) return false;
    return DateTime.now().difference(local) > const Duration(seconds: 75);
  }

  String get opponentName {
    if (!isOnline || roomInfo == null) return '';
    return (isHost ? roomInfo!.guestName : roomInfo!.hostName) ?? '';
  }

  String get myColorName => playerColor == Player.gold ? 'gold' : 'red';

  GameProvider(this.online) {
    ai = AIService(aiDifficulty);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // A backgrounded web/mobile tab can stop delivering Firestore snapshots.
    // Pull the room once when the player comes back so presence and the
    // "opponent left" state are never stale.
    if (state == AppLifecycleState.resumed &&
        isOnline &&
        roomId != null) {
      _resyncRoom();
    }
  }

  void setMode(GameMode m, {Difficulty? difficulty}) {
    mode = m;
    if (difficulty != null) aiDifficulty = difficulty;
    // Always recreate AI from the effective difficulty so selector visibly changes behavior
    ai = AIService(aiDifficulty);
    if (mode != GameMode.online) playerColor = null;
    assert(() {
      debugPrint(
          'GameProvider.setMode $m difficulty=${aiDifficulty.name} ai=${ai.difficulty.name}');
      return true;
    }());
    notifyListeners();
  }

  Future<void> newLocalGame() async {
    _aiTurnId++; // cancel any pending AI
    _aiWantsAnotherTurn = false;
    aiThinking = false;
    await _detachCurrentRoom();
    s = GameState();
    playerColor = null;
    playerId = null;
    playerName = null;
    lastMoveFromIndex = null;
    lastMoveToIndex = null;
    notifyListeners();
  }

  /// Drops the current room locally and tells the server we left.
  ///
  /// Used both by explicit leave actions and by starting a new game, so a
  /// stale room can never keep receiving presence updates.
  Future<void> _detachCurrentRoom() async {
    final oldRoom = roomId;
    final wasHost = isHost;
    roomId = null;
    roomInfo = null;
    _lastOpponentSeenAt = null;
    _opponentSeenLocal = null;
    _chatSub?.cancel();
    _chatSub = null;
    _chatRoomId = null;
    _lastChatMessageId = null;
    unreadChat = 0;
    chatOpen = false;
    _presenceTimer?.cancel();
    _resyncTimer?.cancel();
    _writeEpoch++;
    _writeQueue = Future<void>.value();
    await _cancelStream();
    if (oldRoom != null) {
      await online.leaveRoom(oldRoom, isHost: wasHost);
    }
  }

  /// Resets all per-match state before entering a local game.
  Future<void> startLocalGame(GameMode m, {Difficulty? difficulty}) async {
    await newLocalGame();
    setMode(m, difficulty: difficulty);
  }

  /// Stops AI/search work when the game screen is closed.
  void stopActiveGame() {
    _aiTurnId++;
    _aiWantsAnotherTurn = false;
    aiThinking = false;
    if (isOnline && roomId != null) {
      // Fire-and-forget: dispose cannot await.
      leaveOnlineRoom();
    } else {
      notifyListeners();
    }
  }

  Future<String> createOnlineRoom({
    String? hostId,
    String? hostName,
    String? hostPhoto,
    int? hostRating,
    bool isPublic = false,
  }) async {
    _aiTurnId++;
    _aiWantsAnotherTurn = false;
    aiThinking = false;
    await _detachCurrentRoom();
    mode = GameMode.online;
    s = GameState();
    roomInfo = null;
    playerColor = Player.red;
    playerId = hostId;
    playerName = hostName;
    lastMoveFromIndex = null;
    lastMoveToIndex = null;
    try {
      final id = await online.createRoom(
        s,
        hostId: hostId,
        hostName: hostName,
        hostPhoto: hostPhoto,
        hostRating: hostRating,
        isPublic: isPublic,
      );
      roomId = id;
      await _subscribe(id);
      _startPresence(isHost: true);
      notifyListeners();
      return id;
    } catch (_) {
      playerColor = null;
      playerId = null;
      playerName = null;
      notifyListeners();
      rethrow;
    }
  }

  /// Public matchmaking: join the newest fresh public room, or open one.
  ///
  /// The lookup and the join are separate calls, so another guest can win the
  /// race. In that case we retry the next room before creating our own.
  Future<QuickMatchOutcome> quickMatch({
    String? playerId,
    String? playerName,
    String? playerPhoto,
    int? playerRating,
  }) async {
    for (var attempt = 0; attempt < 3; attempt++) {
      final open = await online.findOpenPublicRoom(excludeHostId: playerId);
      if (open == null) break;
      try {
        await joinOnlineRoom(
          open.id,
          guestId: playerId,
          guestName: playerName,
          guestPhoto: playerPhoto,
          guestRating: playerRating,
        );
        return QuickMatchOutcome.joined;
      } on OnlineException catch (error) {
        if (error.code == OnlineErrorCode.roomFull ||
            error.code == OnlineErrorCode.roomNotFound) {
          continue;
        }
        rethrow;
      }
    }

    await createOnlineRoom(
      hostId: playerId,
      hostName: playerName,
      hostPhoto: playerPhoto,
      hostRating: playerRating,
      isPublic: true,
    );
    return QuickMatchOutcome.created;
  }

  Future<void> joinOnlineRoom(
    String id, {
    String? guestId,
    String? guestName,
    String? guestPhoto,
    int? guestRating,
  }) async {
    // Validate and claim a seat before touching local state, so a failed join
    // never leaves the player in a half-connected room.
    await online.joinRoom(
      id,
      guestId: guestId,
      guestName: guestName,
      guestPhoto: guestPhoto,
      guestRating: guestRating,
    );
    _aiTurnId++;
    _aiWantsAnotherTurn = false;
    aiThinking = false;
    await _detachCurrentRoom();
    mode = GameMode.online;
    roomId = id;
    roomInfo = null;
    playerColor = Player.gold;
    playerId = guestId;
    playerName = guestName;
    s = GameState();
    lastMoveFromIndex = null;
    lastMoveToIndex = null;
    await _subscribe(id);
    _startPresence(isHost: false);
    notifyListeners();
  }

  Future<void> _subscribe(String id) async {
    await _cancelStream();
    _sub = online.watchRoom(id).listen(
      (info) {
        _onRoomSnapshot(info);
      },
      onError: (Object error) {
        debugPrint('Room stream error: $error');
        notifyListeners();
      },
    );
    _startResync();
    _startChatWatch(id);
  }

  /// Safety net for Firestore listeners that go quiet in a background tab.
  ///
  /// The listener remains the primary path; this only pulls the room when the
  /// status, presence or revision actually changed, so it is cheap.
  void _startResync() {
    _resyncTimer?.cancel();
    _resyncTimer = Timer.periodic(
      const Duration(seconds: 12),
      (_) => _resyncRoom(),
    );
  }

  Future<void> _resyncRoom() async {
    final id = roomId;
    if (id == null || !isOnline) return;
    if (roomAbandoned) {
      _resyncTimer?.cancel();
      return;
    }
    try {
      final info = await online.fetchRoom(id);
      if (_disposed || info == null || roomId != id) return;
      // Always feed the snapshot through: it also refreshes the opponent's
      // heartbeat time, which is what the offline banner depends on.
      _onRoomSnapshot(info);
    } catch (error) {
      debugPrint('Room resync failed: $error');
    }
  }

  void _trackOpponentHeartbeat(RoomInfo info) {
    final seen = isHost ? info.guestSeenAt : info.hostSeenAt;
    if (seen != null && seen != _lastOpponentSeenAt) {
      _lastOpponentSeenAt = seen;
      _opponentSeenLocal = DateTime.now();
    }
  }

  /// Watches the in-room chat even while the sheet is closed so the chat icon
  /// can show an unread badge and the game screen can announce new messages.
  void _startChatWatch(String id) {
    _chatSub?.cancel();
    _chatSub = null;
    _chatRoomId = id;
    _lastChatMessageId = null;
    _chatReady = false;
    unreadChat = 0;
    _chatSub = _chat.watchMessages(id).listen(
      _onChatMessages,
      onError: (Object error) {
        debugPrint('Chat stream error: $error');
      },
    );
  }

  void _onChatMessages(List<ChatMessage> messages) {
    if (_disposed) return;
    if (!_chatReady) {
      // The listener always emits an initial snapshot. Treat only that one as
      // history; the first real message in a fresh room must still alert.
      _chatReady = true;
      _lastChatMessageId = messages.isEmpty ? null : messages.last.id;
      return;
    }
    if (messages.isEmpty) return;
    final last = messages.last;
    if (last.id == _lastChatMessageId) return;

    final previousIndex =
        messages.indexWhere((m) => m.id == _lastChatMessageId);
    final fresh = previousIndex >= 0
        ? messages.sublist(previousIndex + 1)
        : messages;
    _lastChatMessageId = last.id;

    if (chatOpen) return;
    final incoming = fresh.where((m) => !_isMineMessage(m)).length;
    if (incoming == 0) return;
    unreadChat += incoming;
    notifyListeners();
  }

  bool _isMineMessage(ChatMessage message) {
    final id = playerId;
    if (message.senderId.isNotEmpty && id != null && message.senderId == id) {
      return true;
    }
    final name = playerName;
    return message.senderId.isEmpty &&
        name != null &&
        message.senderName == name;
  }

  void setChatOpen(bool open) {
    chatOpen = open;
    if (open) unreadChat = 0;
    notifyListeners();
  }

  void markChatRead() {
    if (unreadChat == 0) return;
    unreadChat = 0;
    notifyListeners();
  }

  void _onRoomSnapshot(RoomInfo info) {
    if (_disposed) return;
    final previousRevision = s.revision;
    roomInfo = info;
    _trackOpponentHeartbeat(info);
    final remote = info.state;

    if (info.isAbandoned) {
      _presenceTimer?.cancel();
      _resyncTimer?.cancel();
      // Any queued local move is meaningless once the opponent has left.
      _writeEpoch++;
    }

    // Adopt remote state only when it is genuinely newer. Equal revisions
    // arrive on presence heartbeats and on our own write echo; adopting them
    // would wipe a local selection or the last-move glow.
    final shouldAdopt = remote.revision > previousRevision;
    if (shouldAdopt) {
      final localRecorded = s.resultRecorded;
      remote.resultRecorded = localRecorded;
      s = remote;
      lastMoveFromIndex = null;
      lastMoveToIndex = null;
    }
    notifyListeners();
  }

  Future<void> _recoverFromConflict() async {
    final id = roomId;
    if (id == null) return;
    try {
      final info = await online.fetchRoom(id);
      if (info == null || roomId != id) return;
      // A conflict means the server is authoritative, even when the local
      // optimistic revision had run ahead by more than one. Force-adopt it.
      roomInfo = info;
      final remote = info.state;
      remote.resultRecorded = s.resultRecorded;
      s = remote;
      lastMoveFromIndex = null;
      lastMoveToIndex = null;
      notifyListeners();
    } catch (error) {
      debugPrint('Online resync failed: $error');
    }
  }

  void _startPresence({required bool isHost}) {
    _presenceTimer?.cancel();
    final current = roomId;
    if (current != null) {
      online.setPresence(current, isHost: isHost, online: true);
    }
    _presenceTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      final id = roomId;
      if (id == null) return;
      online.setPresence(id, isHost: isHost, online: true);
    });
  }

  Future<void> leaveOnlineRoom() async {
    await _detachCurrentRoom();
    playerColor = null;
    playerId = null;
    playerName = null;
    lastMoveFromIndex = null;
    lastMoveToIndex = null;
    notifyListeners();
  }

  Future<void> _cancelStream() async {
    await _sub?.cancel();
    _sub = null;
  }

  @override
  void dispose() {
    _disposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _presenceTimer?.cancel();
    _resyncTimer?.cancel();
    _sub?.cancel();
    _chatSub?.cancel();
    super.dispose();
  }

  int _playerValue(Player p) => p == Player.red ? 1 : 2;

  bool get canPlace => s.phase == Phase.placement;
  bool get canPlay => s.phase == Phase.play;

  List<int> neighbors(int idx) => BoardUtils.neighbors(idx);

  bool isOrthogonalNeighbor(int a, int b) =>
      BoardUtils.isOrthogonalNeighbor(a, b);

  void addLog(String msg) {
    s.gameLog.add('${s.gameLog.length + 1}. $msg');
  }

  void _commit() {
    final id = roomId;
    if (id != null) {
      // Increment a local revision and write the snapshot through a serial
      // queue. The transaction rejects the write if the opponent moved first,
      // so neither player can silently roll the other back.
      final expected = s.revision;
      s.revision = expected + 1;
      // Selection is a local affordance; the wire snapshot only needs the
      // board, turn, score and the last moved square.
      final snapshot = s.copyWith(clearSelection: true);
      final epoch = _writeEpoch;
      _writeQueue = _writeQueue.then((_) async {
        if (epoch != _writeEpoch || roomId != id) {
          return;
        }
        var accepted = false;
        try {
          accepted = await online.pushState(
            id,
            snapshot,
            expectedRevision: expected,
          );
        } catch (error) {
          debugPrint('Online push failed: $error');
        }
        if (!accepted && epoch == _writeEpoch && roomId == id) {
          _writeEpoch++;
          await _recoverFromConflict();
        }
      });
    }
    notifyListeners();
  }

  // Placement: two pieces per turn, center locked
  void placeAt(int idx, {bool aiMove = false}) {
    if (!canPlace) {
      return;
    }
    if (idx < 0 || idx >= GameConstants.cellCount) {
      return;
    }
    // Humans may not place on the AI's turn, but the AI executor must.
    if (!aiMove && mode == GameMode.singlePlayer && s.turn == Player.gold) {
      return;
    }
    if (mode == GameMode.online) {
      if (playerColor == null) return;
      if (roomInfo == null || !roomInfo!.isPlaying) return;
      if (roomAbandoned) return;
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
    if (s.turn == Player.gold) {
      _maybeRunAI();
    }
  }

  List<int> capturesAfterMove(List<int> cells, int idx, int myVal) =>
      BoardUtils.capturesAfterMove(cells, idx, myVal);

  bool hasFurtherCapture(List<int> cells, int idx, int myVal) =>
      BoardUtils.hasFurtherCapture(cells, idx, myVal);

  void selectOrMove(int idx, {bool aiMove = false}) {
    if (s.phase != Phase.play) return;
    if (idx < 0 || idx >= GameConstants.cellCount) return;
    if (!aiMove && mode == GameMode.singlePlayer && s.turn == Player.gold) {
      return;
    }
    if (mode == GameMode.online) {
      if (playerColor == null) return;
      if (roomInfo == null || !roomInfo!.isPlaying) return;
      if (roomAbandoned) return;
    }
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
      // A chain capture is mandatory: only continuation squares that actually
      // capture another enemy piece are legal.
      final probe = List<int>.from(s.cells)
        ..[idx] = myVal
        ..[s.selectedIndex!] = 0;
      if (capturesAfterMove(probe, idx, myVal).isEmpty) {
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
        // Selection is a local affordance; don't spend a Firestore write on
        // it. The next real move commits the authoritative state.
        if (isOnline) {
          notifyListeners();
        } else {
          _commit();
        }
      }
      return;
    }

    if (s.cells[idx] == myVal) {
      s.selectedIndex = idx;
      s.highlightedMoves =
          neighbors(idx).where((n) => s.cells[n] == 0).toList();
      if (isOnline) {
        notifyListeners();
      } else {
        _commit();
      }
      return;
    }

    final from = s.selectedIndex!;
    if (!isOrthogonalNeighbor(from, idx) || s.cells[idx] != 0) return;
    _applyMove(from: from, to: idx, myVal: myVal);
  }

  void _applyMove({required int from, required int to, required int myVal}) {
    if (s.phase != Phase.play) return;
    if (s.cells[from] != myVal || s.cells[to] != 0) return;
    if (!isOrthogonalNeighbor(from, to)) return;
    final mover = s.turn;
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

    // Record the last move for the board glow and the replay button. Keep it
    // after the turn ends so the opponent can see what just happened.
    lastMoveFromIndex = from;
    lastMoveToIndex = to;
    s.lastMovedIndex = to;

    if (caps.isNotEmpty) {
      sound.playCapture();
    } else {
      sound.playMove();
    }

    if (enemyCount == 0) {
      s.phase = Phase.ended;
      s.selectedIndex = null;
      s.extraCaptureMove = false;
      if (myVal == 1) {
        s.redWon = true;
        s.redScore++;
      } else {
        s.goldWon = true;
        s.goldScore++;
      }
      sound.playGameOver();
    } else {
      final extra = caps.isNotEmpty && hasFurtherCapture(cells, to, myVal);
      s.selectedIndex = extra ? to : null;
      s.extraCaptureMove = extra;
      if (extra) {
        // Only continuation squares that capture again are legal.
        s.highlightedMoves = neighbors(to)
            .where((n) => s.cells[n] == 0)
            .where((n) => capturesAfterMove(
                    List<int>.from(s.cells), n, myVal)
                .isNotEmpty)
            .toList();
      }
    }

    addLog(
        '${mover == Player.red ? 'الأحمر' : 'الذهبي'} حرّك من ${from + 1} إلى ${to + 1}${caps.isNotEmpty ? ' وأكل ${caps.length}' : ''}');

    if (s.phase == Phase.play && !s.extraCaptureMove) {
      s.turn = mover == Player.red ? Player.gold : Player.red;
      if (!hasAnyMove(s.turn)) {
        _passOrEndTurn();
      }
    }

    _commit();
    if (s.phase == Phase.play &&
        !s.extraCaptureMove &&
        s.turn == Player.gold) {
      _maybeRunAI();
    }
  }

  bool hasAnyMove(Player p) => BoardUtils.hasAnyMove(s.cells, _playerValue(p));

  /// The player to move has no legal move. In Seega the turn passes back to
  /// the opponent; if neither side can move, the game ends on piece count.
  void _passOrEndTurn() {
    final other = s.turn == Player.red ? Player.gold : Player.red;
    if (hasAnyMove(other)) {
      s.turn = other;
      s.selectedIndex = null;
      s.extraCaptureMove = false;
      s.highlightedMoves.clear();
      sound.playTurnChange();
      addLog('تم تمرير الدور (لا توجد حركات متاحة)');
      return;
    }

    final redCount = BoardUtils.countPieces(s.cells, 1);
    final goldCount = BoardUtils.countPieces(s.cells, 2);
    s.phase = Phase.ended;
    s.redWon = redCount > goldCount;
    s.goldWon = goldCount > redCount;
    s.selectedIndex = null;
    s.highlightedMoves.clear();
    s.extraCaptureMove = false;
    sound.playGameOver();
    addLog(s.redWon == s.goldWon
        ? 'انتهت المباراة بتعادل'
        : 'انتصر ${s.redWon ? 'الأحمر' : 'الذهبي'}');
  }

  void ensureTurnHasMoveOrPass() {
    if (s.phase != Phase.play) return;
    if (hasAnyMove(s.turn)) return;
    _passOrEndTurn();
    _commit();
    if (s.phase == Phase.play && s.turn == Player.gold) {
      _maybeRunAI();
    }
  }

  /// Starts the AI only when it is actually its turn in single-player.
  /// If the AI is already thinking (for example after the human was forced to
  /// pass), remember that it owes itself another turn.
  void _maybeRunAI() {
    if (mode != GameMode.singlePlayer) return;
    if (s.phase == Phase.ended || s.turn != Player.gold) return;
    if (aiThinking) {
      if (s.phase == Phase.play && !s.extraCaptureMove) {
        _aiWantsAnotherTurn = true;
      }
      return;
    }
    _makeAITurn();
  }

  void _makeAITurn() async {
    if (mode != GameMode.singlePlayer ||
        s.phase == Phase.ended ||
        s.turn != Player.gold ||
        aiThinking) {
      return;
    }
    final turnId = ++_aiTurnId;
    aiThinking = true;
    notifyListeners();
    try {
      await Future.delayed(Duration(milliseconds: ai.thinkingMs()));
      if (turnId != _aiTurnId || s.phase == Phase.ended) return;

      if (s.phase == Phase.placement && s.turn == Player.gold) {
        // The AI places two pieces per turn. Keep aiThinking true throughout
        // so the board stays locked and a recursive call cannot interleave.
        for (int step = 0; step < 2; step++) {
          if (s.phase != Phase.placement || s.turn != Player.gold) break;
          var idx = ai.pickPlacement(s.cells);
          if (idx == null) {
            for (int i = 0; i < GameConstants.cellCount; i++) {
              if (i != middleIndex && s.cells[i] == 0) {
                idx = i;
                break;
              }
            }
          }
          if (idx == null) break;
          placeAt(idx, aiMove: true);
          if (turnId != _aiTurnId) return;
          if (step == 0) {
            await Future.delayed(const Duration(milliseconds: 260));
            if (turnId != _aiTurnId) return;
          }
        }
      } else if (s.phase == Phase.play && s.turn == Player.gold) {
        final possibleMoves = <Map<String, int>>[];
        for (int i = 0; i < GameConstants.cellCount; i++) {
          if (s.cells[i] == 2) {
            for (final neighbor in neighbors(i)) {
              if (s.cells[neighbor] == 0) {
                possibleMoves.add({'from': i, 'to': neighbor});
              }
            }
          }
        }

        if (possibleMoves.isNotEmpty) {
          // Search returns both source and destination, so the piece that was
          // actually evaluated is the piece that moves.
          final encoded = await ai.pickMoveEncodedAsync(s.cells);
          if (turnId != _aiTurnId) return;

          Map<String, int>? selectedMove;
          if (encoded != null) {
            final from = encoded ~/ 100;
            final to = encoded % 100;
            for (final move in possibleMoves) {
              if (move['from'] == from && move['to'] == to) {
                selectedMove = move;
                break;
              }
            }
          }
          selectedMove ??= possibleMoves[Random().nextInt(possibleMoves.length)];

          final from = selectedMove['from']!;
          final to = selectedMove['to']!;

          s.selectedIndex = from;
          s.highlightedMoves =
              neighbors(from).where((n) => s.cells[n] == 0).toList();
          _commit();

          selectOrMove(to, aiMove: true);

          // Mandatory chain captures with the same piece.
          while (s.extraCaptureMove && s.lastMovedIndex != null) {
            final current = s.lastMovedIndex!;
            final chainMoves = neighbors(current)
                .where((n) => s.cells[n] == 0)
                .where((n) => capturesAfterMove(
                        List<int>.from(s.cells)
                          ..[n] = 2
                          ..[current] = 0,
                        n,
                        2)
                    .isNotEmpty)
                .toList();
            if (chainMoves.isEmpty) break;
            chainMoves.sort((a, b) {
              final ac = capturesAfterMove(
                      List<int>.from(s.cells)
                        ..[a] = 2
                        ..[current] = 0,
                      a,
                      2)
                  .length;
              final bc = capturesAfterMove(
                      List<int>.from(s.cells)
                        ..[b] = 2
                        ..[current] = 0,
                      b,
                      2)
                  .length;
              return bc.compareTo(ac);
            });
            if (turnId != _aiTurnId) return;
            selectOrMove(chainMoves.first, aiMove: true);
          }
        } else {
          ensureTurnHasMoveOrPass();
        }
      }
    } finally {
      if (turnId == _aiTurnId) {
        aiThinking = false;
        notifyListeners();
        if (_aiWantsAnotherTurn) {
          _aiWantsAnotherTurn = false;
          _maybeRunAI();
        }
      }
    }
  }

  /// Ask the AI to take its turn now.
  ///
  /// Only valid in single-player when it is Gold's turn and no chain capture
  /// is pending. This routes through the same guarded executor as the normal
  /// AI turn, so it can never move for the human or in an online match.
  Future<void> replyToLastMove() async {
    if (mode != GameMode.singlePlayer) return;
    if (s.phase != Phase.play || s.turn != Player.gold) return;
    if (s.extraCaptureMove || aiThinking) return;
    _maybeRunAI();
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
