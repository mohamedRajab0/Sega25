import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/user.dart';

/// Service for managing leaderboards and rankings
class LeaderboardService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get global leaderboard (top players by rating)
  Future<List<CloudUser>> getGlobalLeaderboard({
    int limit = 100,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      Query query = _firestore
          .collection('users')
          .orderBy('rating', descending: true)
          .limit(limit);

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final snapshot = await query.get();
      return snapshot.docs.map((doc) => CloudUser.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Get global leaderboard error: $e');
      rethrow;
    }
  }

  /// Get global leaderboard stream
  Stream<List<CloudUser>> getGlobalLeaderboardStream({int limit = 100}) {
    return _firestore
        .collection('users')
        .orderBy('rating', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => CloudUser.fromFirestore(doc)).toList());
  }

  /// Get friends leaderboard (ranked friends)
  Future<List<CloudUser>> getFriendsLeaderboard({
    required String userId,
    required List<String> friendIds,
  }) async {
    try {
      if (friendIds.isEmpty) return [];

      // Firestore 'in' queries are limited to 10 items
      final List<CloudUser> friends = [];

      for (int i = 0; i < friendIds.length; i += 10) {
        final batch = friendIds.skip(i).take(10).toList();
        final snapshot = await _firestore
            .collection('users')
            .where(FieldPath.documentId, whereIn: batch)
            .get();

        friends.addAll(
          snapshot.docs.map((doc) => CloudUser.fromFirestore(doc)).toList(),
        );
      }

      // Sort by rating
      friends.sort((a, b) => b.rating.compareTo(a.rating));
      return friends;
    } catch (e) {
      debugPrint('Get friends leaderboard error: $e');
      rethrow;
    }
  }

  /// Get user's rank in global leaderboard
  Future<int> getUserGlobalRank(String userId) async {
    try {
      final user = await _firestore.collection('users').doc(userId).get();
      if (!user.exists) return 0;

      final userData = CloudUser.fromFirestore(user);

      // Count users with higher rating
      final snapshot = await _firestore
          .collection('users')
          .where('rating', isGreaterThan: userData.rating)
          .get();

      return snapshot.docs.length + 1;
    } catch (e) {
      debugPrint('Get user global rank error: $e');
      return 0;
    }
  }

  /// Get user's rank among friends
  Future<int> getUserFriendsRank({
    required String userId,
    required List<String> friendIds,
  }) async {
    try {
      final friends = await getFriendsLeaderboard(
        userId: userId,
        friendIds: friendIds,
      );

      // Find user's position
      for (int i = 0; i < friends.length; i++) {
        if (friends[i].userId == userId) {
          return i + 1;
        }
      }

      return 0;
    } catch (e) {
      debugPrint('Get user friends rank error: $e');
      return 0;
    }
  }

  /// Get top winners (by total wins)
  Future<List<CloudUser>> getTopWinners({int limit = 50}) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .orderBy('wins', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => CloudUser.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Get top winners error: $e');
      rethrow;
    }
  }

  /// Get most active players (by total games)
  Future<List<CloudUser>> getMostActivePlayers({int limit = 50}) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .orderBy('totalGames', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => CloudUser.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Get most active players error: $e');
      rethrow;
    }
  }

  /// Get players with best win rate (minimum 10 games)
  Future<List<CloudUser>> getTopWinRate({int limit = 50}) async {
    try {
      // Get users with at least 10 games
      final snapshot = await _firestore
          .collection('users')
          .where('totalGames', isGreaterThanOrEqualTo: 10)
          .get();

      final users =
          snapshot.docs.map((doc) => CloudUser.fromFirestore(doc)).toList();

      // Sort by win rate
      users.sort((a, b) => b.winRate.compareTo(a.winRate));

      return users.take(limit).toList();
    } catch (e) {
      debugPrint('Get top win rate error: $e');
      rethrow;
    }
  }

  /// Get rating distribution (for statistics)
  Future<Map<String, int>> getRatingDistribution() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      final users =
          snapshot.docs.map((doc) => CloudUser.fromFirestore(doc)).toList();

      Map<String, int> distribution = {
        'beginner': 0, // < 1000
        'intermediate': 0, // 1000-1199
        'advanced': 0, // 1200-1399
        'expert': 0, // 1400-1599
        'master': 0, // 1600+
      };

      for (var user in users) {
        if (user.rating < 1000) {
          distribution['beginner'] = distribution['beginner']! + 1;
        } else if (user.rating < 1200) {
          distribution['intermediate'] = distribution['intermediate']! + 1;
        } else if (user.rating < 1400) {
          distribution['advanced'] = distribution['advanced']! + 1;
        } else if (user.rating < 1600) {
          distribution['expert'] = distribution['expert']! + 1;
        } else {
          distribution['master'] = distribution['master']! + 1;
        }
      }

      return distribution;
    } catch (e) {
      debugPrint('Get rating distribution error: $e');
      return {};
    }
  }

  /// Get users near a specific rating (for matchmaking)
  Future<List<CloudUser>> getUsersNearRating({
    required int rating,
    int range = 100,
    int limit = 20,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .where('rating', isGreaterThanOrEqualTo: rating - range)
          .where('rating', isLessThanOrEqualTo: rating + range)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => CloudUser.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Get users near rating error: $e');
      rethrow;
    }
  }

  /// Get online players in rating range (for matchmaking)
  Future<List<CloudUser>> getOnlinePlayersInRange({
    required int rating,
    int range = 100,
    int limit = 20,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .where('isOnline', isEqualTo: true)
          .where('rating', isGreaterThanOrEqualTo: rating - range)
          .where('rating', isLessThanOrEqualTo: rating + range)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => CloudUser.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Get online players in range error: $e');
      rethrow;
    }
  }

  /// Get leaderboard stats (total players, average rating, etc.)
  Future<Map<String, dynamic>> getLeaderboardStats() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      final users =
          snapshot.docs.map((doc) => CloudUser.fromFirestore(doc)).toList();

      if (users.isEmpty) {
        return {
          'totalPlayers': 0,
          'averageRating': 0,
          'highestRating': 0,
          'lowestRating': 0,
          'totalGames': 0,
        };
      }

      int totalRating = 0;
      int highestRating = users.first.rating;
      int lowestRating = users.first.rating;
      int totalGames = 0;

      for (var user in users) {
        totalRating += user.rating;
        totalGames += user.totalGames;
        if (user.rating > highestRating) highestRating = user.rating;
        if (user.rating < lowestRating) lowestRating = user.rating;
      }

      return {
        'totalPlayers': users.length,
        'averageRating': totalRating ~/ users.length,
        'highestRating': highestRating,
        'lowestRating': lowestRating,
        'totalGames': totalGames,
      };
    } catch (e) {
      debugPrint('Get leaderboard stats error: $e');
      return {};
    }
  }
}
