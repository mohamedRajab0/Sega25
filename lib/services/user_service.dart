import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import '../models/user.dart';

/// Service for managing cloud user profiles in Firestore
class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Users collection reference
  CollectionReference get _usersCollection => _firestore.collection('users');

  /// Create new user profile in Firestore
  Future<void> createUser(CloudUser user) async {
    try {
      await _usersCollection.doc(user.userId).set(user.toFirestore());
    } catch (e) {
      debugPrint('Create user error: $e');
      rethrow;
    }
  }

  /// Get user by ID
  Future<CloudUser?> getUser(String userId) async {
    try {
      final doc = await _usersCollection.doc(userId).get();
      if (!doc.exists) return null;
      return CloudUser.fromFirestore(doc);
    } catch (e) {
      debugPrint('Get user error: $e');
      rethrow;
    }
  }

  /// Get user stream for real-time updates
  Stream<CloudUser?> getUserStream(String userId) {
    return _usersCollection.doc(userId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return CloudUser.fromFirestore(doc);
    });
  }

  /// Update user profile
  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    try {
      await _usersCollection.doc(userId).update(data);
    } catch (e) {
      debugPrint('Update user error: $e');
      rethrow;
    }
  }

  /// Update user's online status
  Future<void> setOnlineStatus(String userId, bool isOnline) async {
    try {
      await _usersCollection.doc(userId).update({
        'isOnline': isOnline,
        'lastActive': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Set online status error: $e');
      rethrow;
    }
  }

  /// Update user's current game
  Future<void> setCurrentGame(String userId, String? gameId) async {
    try {
      await _usersCollection.doc(userId).update({
        'currentGameId': gameId,
        'lastActive': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Set current game error: $e');
      rethrow;
    }
  }

  /// Update user stats after a game
  Future<void> updateGameStats({
    required String userId,
    required String result, // 'win', 'loss', 'draw'
    required String mode, // 'ai_easy', 'ai_medium', etc., 'local', 'online'
    required int newRating,
  }) async {
    try {
      final user = await getUser(userId);
      if (user == null) return;

      // Calculate increments
      final isWin = result == 'win';
      final isLoss = result == 'loss';
      final isDraw = result == 'draw';

      Map<String, dynamic> updates = {
        'totalGames': FieldValue.increment(1),
        'rating': newRating,
        'lastActive': FieldValue.serverTimestamp(),
      };

      // Update best rating
      if (newRating > user.bestRating) {
        updates['bestRating'] = newRating;
      }

      // Update win/loss/draw counts
      if (isWin) updates['wins'] = FieldValue.increment(1);
      if (isLoss) updates['losses'] = FieldValue.increment(1);
      if (isDraw) updates['draws'] = FieldValue.increment(1);

      // Update game mode counts
      if (mode.startsWith('ai_')) {
        updates['aiGames'] = FieldValue.increment(1);

        // Update AI difficulty specific stats
        if (mode == 'ai_easy') {
          if (isWin) updates['aiEasyWins'] = FieldValue.increment(1);
          if (isLoss) updates['aiEasyLosses'] = FieldValue.increment(1);
        } else if (mode == 'ai_medium') {
          if (isWin) updates['aiMediumWins'] = FieldValue.increment(1);
          if (isLoss) updates['aiMediumLosses'] = FieldValue.increment(1);
        } else if (mode == 'ai_hard') {
          if (isWin) updates['aiHardWins'] = FieldValue.increment(1);
          if (isLoss) updates['aiHardLosses'] = FieldValue.increment(1);
        } else if (mode == 'ai_expert') {
          if (isWin) updates['aiExpertWins'] = FieldValue.increment(1);
          if (isLoss) updates['aiExpertLosses'] = FieldValue.increment(1);
        }
      } else if (mode == 'local') {
        updates['localGames'] = FieldValue.increment(1);
      } else if (mode == 'online') {
        updates['onlineGames'] = FieldValue.increment(1);
      }

      await _usersCollection.doc(userId).update(updates);
    } catch (e) {
      debugPrint('Update game stats error: $e');
      rethrow;
    }
  }

  /// Search users by display name
  Future<List<CloudUser>> searchUsers(String query, {int limit = 20}) async {
    try {
      if (query.isEmpty) return [];

      // Firestore doesn't support case-insensitive search directly
      // This is a basic implementation - consider using Algolia or similar for production
      final snapshot = await _usersCollection
          .where('displayName', isGreaterThanOrEqualTo: query)
          .where('displayName', isLessThanOrEqualTo: '$query\uf8ff')
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => CloudUser.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Search users error: $e');
      rethrow;
    }
  }

  /// Get top users by rating (leaderboard)
  Future<List<CloudUser>> getTopUsers({int limit = 100}) async {
    try {
      final snapshot = await _usersCollection
          .orderBy('rating', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => CloudUser.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('Get top users error: $e');
      rethrow;
    }
  }

  /// Get user's rank (position in leaderboard)
  Future<int> getUserRank(String userId) async {
    try {
      final user = await getUser(userId);
      if (user == null) return 0;

      // Count users with higher rating
      final snapshot = await _usersCollection
          .where('rating', isGreaterThan: user.rating)
          .get();

      return snapshot.docs.length + 1;
    } catch (e) {
      debugPrint('Get user rank error: $e');
      return 0;
    }
  }

  /// Upload profile picture to Firebase Storage
  Future<String?> uploadProfilePicture(String userId, File imageFile) async {
    try {
      final ref = _storage.ref().child('profile_pictures/$userId.jpg');
      final uploadTask = await ref.putFile(imageFile);
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      // Update user's photoURL
      await updateUser(userId, {'photoURL': downloadUrl});

      return downloadUrl;
    } catch (e) {
      debugPrint('Upload profile picture error: $e');
      rethrow;
    }
  }

  /// Upload profile picture from bytes (for web)
  Future<String?> uploadProfilePictureBytes(
    String userId,
    Uint8List bytes,
    String fileName,
  ) async {
    try {
      final ref = _storage.ref().child('profile_pictures/$userId.jpg');
      final uploadTask = await ref.putData(bytes);
      final downloadUrl = await uploadTask.ref.getDownloadURL();

      // Update user's photoURL
      await updateUser(userId, {'photoURL': downloadUrl});

      return downloadUrl;
    } catch (e) {
      debugPrint('Upload profile picture bytes error: $e');
      rethrow;
    }
  }

  /// Delete user profile
  Future<void> deleteUser(String userId) async {
    try {
      // Delete profile picture from storage
      try {
        await _storage.ref().child('profile_pictures/$userId.jpg').delete();
      } catch (e) {
        debugPrint('Profile picture deletion skipped: $e');
      }

      // Delete user document
      await _usersCollection.doc(userId).delete();
    } catch (e) {
      debugPrint('Delete user error: $e');
      rethrow;
    }
  }

  /// Get online users
  Stream<List<CloudUser>> getOnlineUsers() {
    return _usersCollection.where('isOnline', isEqualTo: true).snapshots().map(
        (snapshot) =>
            snapshot.docs.map((doc) => CloudUser.fromFirestore(doc)).toList());
  }

  /// Get users by IDs
  Future<List<CloudUser>> getUsersByIds(List<String> userIds) async {
    try {
      if (userIds.isEmpty) return [];

      // Firestore 'in' queries are limited to 10 items
      final List<CloudUser> users = [];

      for (int i = 0; i < userIds.length; i += 10) {
        final batch = userIds.skip(i).take(10).toList();
        final snapshot = await _usersCollection
            .where(FieldPath.documentId, whereIn: batch)
            .get();

        users.addAll(
          snapshot.docs.map((doc) => CloudUser.fromFirestore(doc)).toList(),
        );
      }

      return users;
    } catch (e) {
      debugPrint('Get users by IDs error: $e');
      rethrow;
    }
  }
}
