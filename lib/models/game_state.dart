import 'enums.dart';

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
  })  : cells = cells ?? List<int>.filled(25, 0),
        highlightedMoves = highlightedMoves ?? <int>[],
        gameLog = gameLog ?? <String>[];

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
      };

  factory GameState.fromMap(Map<String, dynamic> m) => GameState(
        cells: (m['cells'] as List).map((e) => e as int).toList(),
        phase: Phase.values.firstWhere(
            (e) => e.name == (m['phase'] ?? 'placement'),
            orElse: () => Phase.placement),
        turn: Player.values.firstWhere((e) => e.name == (m['turn'] ?? 'red'),
            orElse: () => Player.red),
        redPlaced: (m['redPlaced'] ?? 0) as int,
        goldPlaced: (m['goldPlaced'] ?? 0) as int,
        placementStepForTurn: (m['placementStepForTurn'] ?? 0) as int,
        redWon: (m['redWon'] ?? false) as bool,
        goldWon: (m['goldWon'] ?? false) as bool,
        redScore: (m['redScore'] ?? 0) as int,
        goldScore: (m['goldScore'] ?? 0) as int,
        selectedIndex: m['selectedIndex'] as int?,
        lastMovedIndex: m['lastMovedIndex'] as int?,
        extraCaptureMove: (m['extraCaptureMove'] ?? false) as bool,
        gameLog: (m['gameLog'] as List?)?.map((e) => e.toString()).toList() ??
            <String>[],
        resultRecorded: (m['resultRecorded'] ?? false) as bool,
      );
}
