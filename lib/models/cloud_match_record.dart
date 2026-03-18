import 'package:cloud_firestore/cloud_firestore.dart';

/// Cloud match record for storing game history in Firestore
class CloudMatchRecord {
  final String matchId;
  final String player1Id;
  final String player2Id;
  final String player1Name;
  final String player2Name;
  final String? player1Photo;
  final String? player2Photo;
  final String winner; // 'player1', 'player2', 'draw'
  final String mode; // 'online', 'ai_easy', etc.
  final int player1RatingBefore;
  final int player2RatingBefore;
  final int player1RatingAfter;
  final int player2RatingAfter;
  final DateTime timestamp;
  final int totalMoves;
  final Duration gameDuration;
  final Map<String, dynamic>? finalGameState;

  CloudMatchRecord({
    required this.matchId,
    required this.player1Id,
    required this.player2Id,
    required this.player1Name,
    required this.player2Name,
    this.player1Photo,
    this.player2Photo,
    required this.winner,
    required this.mode,
    required this.player1RatingBefore,
    required this.player2RatingBefore,
    required this.player1RatingAfter,
    required this.player2RatingAfter,
    DateTime? timestamp,
    this.totalMoves = 0,
    Duration? gameDuration,
    this.finalGameState,
  })  : timestamp = timestamp ?? DateTime.now(),
        gameDuration = gameDuration ?? Duration.zero;

  /// Create from Firestore document
  factory CloudMatchRecord.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CloudMatchRecord(
      matchId: doc.id,
      player1Id: data['player1Id'] ?? '',
      player2Id: data['player2Id'] ?? '',
      player1Name: data['player1Name'] ?? '',
      player2Name: data['player2Name'] ?? '',
      player1Photo: data['player1Photo'],
      player2Photo: data['player2Photo'],
      winner: data['winner'] ?? 'draw',
      mode: data['mode'] ?? 'online',
      player1RatingBefore: data['player1RatingBefore'] ?? 1200,
      player2RatingBefore: data['player2RatingBefore'] ?? 1200,
      player1RatingAfter: data['player1RatingAfter'] ?? 1200,
      player2RatingAfter: data['player2RatingAfter'] ?? 1200,
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      totalMoves: data['totalMoves'] ?? 0,
      gameDuration: Duration(seconds: data['gameDurationSeconds'] ?? 0),
      finalGameState: data['finalGameState'] as Map<String, dynamic>?,
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'player1Id': player1Id,
      'player2Id': player2Id,
      'player1Name': player1Name,
      'player2Name': player2Name,
      'player1Photo': player1Photo,
      'player2Photo': player2Photo,
      'winner': winner,
      'mode': mode,
      'player1RatingBefore': player1RatingBefore,
      'player2RatingBefore': player2RatingBefore,
      'player1RatingAfter': player1RatingAfter,
      'player2RatingAfter': player2RatingAfter,
      'timestamp': Timestamp.fromDate(timestamp),
      'totalMoves': totalMoves,
      'gameDurationSeconds': gameDuration.inSeconds,
      'finalGameState': finalGameState,
    };
  }

  /// Get result for a specific player
  String getResultForPlayer(String playerId) {
    if (winner == 'draw') return 'draw';
    if (winner == 'player1' && playerId == player1Id) return 'win';
    if (winner == 'player2' && playerId == player2Id) return 'win';
    return 'loss';
  }

  /// Get opponent name for a specific player
  String getOpponentName(String playerId) {
    return playerId == player1Id ? player2Name : player1Name;
  }

  /// Get rating change for a specific player
  int getRatingChange(String playerId) {
    if (playerId == player1Id) {
      return player1RatingAfter - player1RatingBefore;
    } else {
      return player2RatingAfter - player2RatingBefore;
    }
  }
}
