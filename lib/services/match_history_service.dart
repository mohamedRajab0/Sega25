import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/cloud_match_record.dart';

/// Service for managing match history in Firestore
class MatchHistoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Matches collection reference
  CollectionReference get _matchesCollection =>
      _firestore.collection('matches');

  /// Create new match record
  Future<String> createMatch(CloudMatchRecord match) async {
    try {
      final docRef = await _matchesCollection.add(match.toFirestore());
      return docRef.id;
    } catch (e) {
      debugPrint('Create match error: $e');
      rethrow;
    }
  }

  /// Get match by ID
  Future<CloudMatchRecord?> getMatch(String matchId) async {
    try {
      final doc = await _matchesCollection.doc(matchId).get();
      if (!doc.exists) return null;
      return CloudMatchRecord.fromFirestore(doc);
    } catch (e) {
      debugPrint('Get match error: $e');
      rethrow;
    }
  }

  /// Get user's match history with pagination
  Future<List<CloudMatchRecord>> getUserMatches({
    required String userId,
    int limit = 50,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      Query query = _matchesCollection
          .where('player1Id', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .limit(limit);

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final snapshot1 = await query.get();

      // Also get matches where user is player2
      Query query2 = _matchesCollection
          .where('player2Id', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .limit(limit);

      if (startAfter != null) {
        query2 = query2.startAfterDocument(startAfter);
      }

      final snapshot2 = await query2.get();

      // Combine and sort results
      final allDocs = [...snapshot1.docs, ...snapshot2.docs];
      allDocs.sort((a, b) {
        final aTime =
            (a.data() as Map<String, dynamic>)['timestamp'] as Timestamp;
        final bTime =
            (b.data() as Map<String, dynamic>)['timestamp'] as Timestamp;
        return bTime.compareTo(aTime);
      });

      // Take only the requested limit
      final limitedDocs = allDocs.take(limit).toList();

      return limitedDocs
          .map((doc) => CloudMatchRecord.fromFirestore(doc))
          .toList();
    } catch (e) {
      debugPrint('Get user matches error: $e');
      rethrow;
    }
  }

  /// Get user's match history stream
  Stream<List<CloudMatchRecord>> getUserMatchesStream({
    required String userId,
    int limit = 50,
  }) {
    // Note: This is simplified - combining two queries in a stream is complex
    // In production, consider using a composite index or denormalizing data
    return _matchesCollection
        .where('player1Id', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CloudMatchRecord.fromFirestore(doc))
            .toList());
  }

  /// Get matches between two specific users
  Future<List<CloudMatchRecord>> getMatchesBetweenUsers({
    required String userId1,
    required String userId2,
    int limit = 20,
  }) async {
    try {
      // Get matches where user1 is player1 and user2 is player2
      final snapshot1 = await _matchesCollection
          .where('player1Id', isEqualTo: userId1)
          .where('player2Id', isEqualTo: userId2)
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();

      // Get matches where user1 is player2 and user2 is player1
      final snapshot2 = await _matchesCollection
          .where('player1Id', isEqualTo: userId2)
          .where('player2Id', isEqualTo: userId1)
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();

      final allDocs = [...snapshot1.docs, ...snapshot2.docs];
      allDocs.sort((a, b) {
        final aTime =
            (a.data() as Map<String, dynamic>)['timestamp'] as Timestamp;
        final bTime =
            (b.data() as Map<String, dynamic>)['timestamp'] as Timestamp;
        return bTime.compareTo(aTime);
      });

      return allDocs
          .take(limit)
          .map((doc) => CloudMatchRecord.fromFirestore(doc))
          .toList();
    } catch (e) {
      debugPrint('Get matches between users error: $e');
      rethrow;
    }
  }

  /// Get user statistics from match history
  Future<Map<String, dynamic>> getUserStats(String userId) async {
    try {
      final matches = await getUserMatches(userId: userId, limit: 1000);

      int wins = 0;
      int losses = 0;
      int draws = 0;
      int totalRatingChange = 0;

      for (var match in matches) {
        final result = match.getResultForPlayer(userId);
        if (result == 'win') wins++;
        if (result == 'loss') losses++;
        if (result == 'draw') draws++;

        totalRatingChange += match.getRatingChange(userId);
      }

      return {
        'totalMatches': matches.length,
        'wins': wins,
        'losses': losses,
        'draws': draws,
        'winRate': matches.isNotEmpty ? (wins / matches.length) * 100 : 0.0,
        'totalRatingChange': totalRatingChange,
        'averageRatingChange':
            matches.isNotEmpty ? totalRatingChange / matches.length : 0.0,
      };
    } catch (e) {
      debugPrint('Get user stats error: $e');
      return {};
    }
  }

  /// Get recent matches (global)
  Future<List<CloudMatchRecord>> getRecentMatches({int limit = 20}) async {
    try {
      final snapshot = await _matchesCollection
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => CloudMatchRecord.fromFirestore(doc))
          .toList();
    } catch (e) {
      debugPrint('Get recent matches error: $e');
      rethrow;
    }
  }

  /// Delete old matches (for cleanup)
  Future<void> deleteMatchesOlderThan(Duration duration) async {
    try {
      final cutoffDate = DateTime.now().subtract(duration);
      final snapshot = await _matchesCollection
          .where('timestamp', isLessThan: Timestamp.fromDate(cutoffDate))
          .get();

      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Delete old matches error: $e');
      rethrow;
    }
  }

  /// Get win/loss record against specific opponent
  Future<Map<String, int>> getHeadToHeadRecord({
    required String userId,
    required String opponentId,
  }) async {
    try {
      final matches = await getMatchesBetweenUsers(
        userId1: userId,
        userId2: opponentId,
        limit: 100,
      );

      int wins = 0;
      int losses = 0;
      int draws = 0;

      for (var match in matches) {
        final result = match.getResultForPlayer(userId);
        if (result == 'win') wins++;
        if (result == 'loss') losses++;
        if (result == 'draw') draws++;
      }

      return {
        'wins': wins,
        'losses': losses,
        'draws': draws,
        'total': matches.length,
      };
    } catch (e) {
      debugPrint('Get head to head record error: $e');
      return {'wins': 0, 'losses': 0, 'draws': 0, 'total': 0};
    }
  }
}
