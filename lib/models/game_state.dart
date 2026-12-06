import 'enums.dart';
import '../domain/game_constants.dart';

class GameState {
  List<int> cells;
  Phase phase;
  Player turn;
  int redPlaced;
  int goldPlaced;
  int placementStepForTurn;
  bool redWon;
  bool goldWon;
  int redScore;
  int goldScore;
  int? selectedIndex;
  int? lastMovedIndex;
  bool extraCaptureMove;
  List<int> highlightedMoves;
  List<String> gameLog;
  bool resultRecorded;

  /// Monotonic client-side revision used to reject stale online writes.
  int revision;

  GameState({
    List<int>? cells,
    this.phase = Phase.placement,
    this.turn = Player.red,
    this.redPlaced = 0,
    this.goldPlaced = 0,
    this.placementStepForTurn = 0,
    this.redWon = false,
    this.goldWon = false,
    this.redScore = 0,
    this.goldScore = 0,
    this.selectedIndex,
    this.lastMovedIndex,
    this.extraCaptureMove = false,
    List<int>? highlightedMoves,
    List<String>? gameLog,
    this.resultRecorded = false,
    this.revision = 0,
  })  : cells = cells ?? List<int>.filled(GameConstants.cellCount, 0),
        highlightedMoves = highlightedMoves ?? <int>[],
        gameLog = gameLog ?? <String>[];

  GameState copyWith({
    List<int>? cells,
    Phase? phase,
    Player? turn,
    int? redPlaced,
    int? goldPlaced,
    int? placementStepForTurn,
    bool? redWon,
    bool? goldWon,
    int? redScore,
    int? goldScore,
    int? selectedIndex,
    int? lastMovedIndex,
    bool? extraCaptureMove,
    List<int>? highlightedMoves,
    List<String>? gameLog,
    bool? resultRecorded,
    int? revision,
    bool clearSelection = false,
  }) {
    return GameState(
      cells: cells ?? List<int>.from(this.cells),
      phase: phase ?? this.phase,
      turn: turn ?? this.turn,
      redPlaced: redPlaced ?? this.redPlaced,
      goldPlaced: goldPlaced ?? this.goldPlaced,
      placementStepForTurn: placementStepForTurn ?? this.placementStepForTurn,
      redWon: redWon ?? this.redWon,
      goldWon: goldWon ?? this.goldWon,
      redScore: redScore ?? this.redScore,
      goldScore: goldScore ?? this.goldScore,
      selectedIndex: clearSelection ? null : (selectedIndex ?? this.selectedIndex),
      lastMovedIndex: lastMovedIndex ?? this.lastMovedIndex,
      extraCaptureMove: extraCaptureMove ?? this.extraCaptureMove,
      highlightedMoves:
          highlightedMoves ?? List<int>.from(this.highlightedMoves),
      gameLog: gameLog ?? List<String>.from(this.gameLog),
      resultRecorded: resultRecorded ?? this.resultRecorded,
      revision: revision ?? this.revision,
    );
  }

  Map<String, dynamic> toMap() => {
        'cells': cells,
        'phase': phase.name,
        'turn': turn.name,
        'redPlaced': redPlaced,
        'goldPlaced': goldPlaced,
        'placementStepForTurn': placementStepForTurn,
        'redWon': redWon,
        'goldWon': goldWon,
        'redScore': redScore,
        'goldScore': goldScore,
        'selectedIndex': selectedIndex,
        'lastMovedIndex': lastMovedIndex,
        'extraCaptureMove': extraCaptureMove,
        'gameLog': gameLog,
        'revision': revision,
      };

  static int _asInt(Object? value, [int fallback = 0]) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  static bool _asBool(Object? value) {
    if (value is bool) return value;
    if (value is String) return value.toLowerCase() == 'true';
    if (value is num) return value != 0;
    return false;
  }

  static int _clampInt(Object? value, int min, int max) =>
      _asInt(value).clamp(min, max).toInt();

  static int? _asCellIndex(Object? value) {
    final index = _asInt(value, -1);
    if (index < 0 || index >= GameConstants.cellCount) return null;
    return index;
  }

  /// Parses a Firestore snapshot defensively: old rooms, partially written
  /// documents and hand-edited data must never crash a live match.
  factory GameState.fromMap(Map<String, dynamic> m) {
    final rawCells = m['cells'];
    final cells = <int>[];
    if (rawCells is List) {
      for (final value in rawCells.take(GameConstants.cellCount)) {
        final cell = _asInt(value);
        cells.add(cell == 1 || cell == 2 ? cell : 0);
      }
    }
    while (cells.length < GameConstants.cellCount) {
      cells.add(0);
    }

    final phaseName = m['phase']?.toString() ?? 'placement';
    final turnName = m['turn']?.toString() ?? 'red';
    final rawLog =
        (m['gameLog'] as List?)?.map((e) => e.toString()).toList() ?? <String>[];
    final log = rawLog.length > 80
        ? rawLog.sublist(rawLog.length - 80)
        : rawLog;

    return GameState(
      cells: cells,
      phase: Phase.values.firstWhere(
          (e) => e.name == phaseName,
          orElse: () => Phase.placement),
      turn: Player.values.firstWhere((e) => e.name == turnName,
          orElse: () => Player.red),
      redPlaced: _clampInt(m['redPlaced'], 0, 12),
      goldPlaced: _clampInt(m['goldPlaced'], 0, 12),
      placementStepForTurn: _clampInt(m['placementStepForTurn'], 0, 1),
      redWon: _asBool(m['redWon']),
      goldWon: _asBool(m['goldWon']),
      redScore: _clampInt(m['redScore'], 0, 999),
      goldScore: _clampInt(m['goldScore'], 0, 999),
      selectedIndex: _asCellIndex(m['selectedIndex']),
      lastMovedIndex: _asCellIndex(m['lastMovedIndex']),
      extraCaptureMove: _asBool(m['extraCaptureMove']),
      gameLog: log,
      resultRecorded: _asBool(m['resultRecorded']),
      revision: _clampInt(m['revision'], 0, 1 << 30),
    );
  }
}
