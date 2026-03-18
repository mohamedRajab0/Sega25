import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/friend_request.dart';

/// Service for managing friend relationships and requests
class FriendService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get friends collection for a user
  CollectionReference _getFriendsCollection(String userId) {
    return _firestore.collection('users').doc(userId).collection('friends');
  }

  /// Get friend requests collection for a user
  CollectionReference _getFriendRequestsCollection(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('friendRequests');
  }

  /// Send friend request
  Future<void> sendFriendRequest({
    required String fromUserId,
    required String toUserId,
    required String fromUserName,
    String? fromUserPhoto,
  }) async {
    try {
      // Check if users are already friends
      final isFriend = await areFriends(fromUserId, toUserId);
      if (isFriend) {
        throw Exception('Users are already friends');
      }

      // Check if request already exists
      final existingRequest = await _getFriendRequestsCollection(toUserId)
          .where('fromUserId', isEqualTo: fromUserId)
          .where('status', isEqualTo: 'pending')
          .get();

      if (existingRequest.docs.isNotEmpty) {
        throw Exception('Friend request already sent');
      }

      // Create friend request
      final request = FriendRequest(
        requestId: '',
        fromUserId: fromUserId,
        toUserId: toUserId,
        fromUserName: fromUserName,
        fromUserPhoto: fromUserPhoto,
      );

      await _getFriendRequestsCollection(toUserId).add(request.toFirestore());
    } catch (e) {
      debugPrint('Send friend request error: $e');
      rethrow;
    }
  }

  /// Accept friend request
  Future<void> acceptFriendRequest({
    required String requestId,
    required String userId,
    required String friendUserId,
    required String userName,
    required String friendName,
    String? userPhoto,
    String? friendPhoto,
    int userRating = 1200,
    int friendRating = 1200,
  }) async {
    try {
      final batch = _firestore.batch();

      // Update request status
      final requestRef = _getFriendRequestsCollection(userId).doc(requestId);
      batch.update(requestRef, {
        'status': 'accepted',
        'respondedAt': FieldValue.serverTimestamp(),
      });

      // Add to both users' friends collections
      final friend1 = Friend(
        friendId: '',
        userId: userId,
        friendUserId: friendUserId,
        friendName: friendName,
        friendPhoto: friendPhoto,
        friendRating: friendRating,
      );

      final friend2 = Friend(
        friendId: '',
        userId: friendUserId,
        friendUserId: userId,
        friendName: userName,
        friendPhoto: userPhoto,
        friendRating: userRating,
      );

      batch.set(_getFriendsCollection(userId).doc(friendUserId),
          friend1.toFirestore());
      batch.set(_getFriendsCollection(friendUserId).doc(userId),
          friend2.toFirestore());

      await batch.commit();
    } catch (e) {
      debugPrint('Accept friend request error: $e');
      rethrow;
    }
  }

  /// Reject friend request
  Future<void> rejectFriendRequest(String userId, String requestId) async {
    try {
      await _getFriendRequestsCollection(userId).doc(requestId).update({
        'status': 'rejected',
        'respondedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Reject friend request error: $e');
      rethrow;
    }
  }

  /// Cancel sent friend request
  Future<void> cancelFriendRequest(String toUserId, String requestId) async {
    try {
      await _getFriendRequestsCollection(toUserId).doc(requestId).update({
        'status': 'cancelled',
        'respondedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Cancel friend request error: $e');
      rethrow;
    }
  }

  /// Remove friend
  Future<void> removeFriend(String userId, String friendUserId) async {
    try {
      final batch = _firestore.batch();

      // Remove from both users' friends collections
      batch.delete(_getFriendsCollection(userId).doc(friendUserId));
      batch.delete(_getFriendsCollection(friendUserId).doc(userId));

      await batch.commit();
    } catch (e) {
      debugPrint('Remove friend error: $e');
      rethrow;
    }
  }

  /// Get all friends for a user
  Stream<List<Friend>> getFriendsStream(String userId) {
    return _getFriendsCollection(userId).snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => Friend.fromFirestore(doc)).toList());
  }

  /// Get pending friend requests
  Stream<List<FriendRequest>> getPendingRequestsStream(String userId) {
    return _getFriendRequestsCollection(userId)
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => FriendRequest.fromFirestore(doc))
            .toList());
  }

  /// Get sent friend requests (that are still pending)
  Future<List<FriendRequest>> getSentRequests(String userId) async {
    try {
      // Query all users' friend requests where fromUserId matches
      // Note: This is expensive - in production, consider maintaining a separate collection
      final usersSnapshot = await _firestore.collection('users').get();

      List<FriendRequest> sentRequests = [];
      for (var userDoc in usersSnapshot.docs) {
        final requestsSnapshot = await userDoc.reference
            .collection('friendRequests')
            .where('fromUserId', isEqualTo: userId)
            .where('status', isEqualTo: 'pending')
            .get();

        sentRequests.addAll(
          requestsSnapshot.docs.map((doc) => FriendRequest.fromFirestore(doc)),
        );
      }

      return sentRequests;
    } catch (e) {
      debugPrint('Get sent requests error: $e');
      return [];
    }
  }

  /// Check if two users are friends
  Future<bool> areFriends(String userId, String friendUserId) async {
    try {
      final doc = await _getFriendsCollection(userId).doc(friendUserId).get();
      return doc.exists;
    } catch (e) {
      debugPrint('Check if friends error: $e');
      return false;
    }
  }

  /// Get friend count
  Future<int> getFriendCount(String userId) async {
    try {
      final snapshot = await _getFriendsCollection(userId).get();
      return snapshot.docs.length;
    } catch (e) {
      debugPrint('Get friend count error: $e');
      return 0;
    }
  }

  /// Update friend's info (when they change name, photo, rating, etc.)
  Future<void> updateFriendInfo({
    required String userId,
    required String friendUserId,
    String? friendName,
    String? friendPhoto,
    int? friendRating,
    bool? isOnline,
  }) async {
    try {
      final Map<String, dynamic> updates = {};
      if (friendName != null) updates['friendName'] = friendName;
      if (friendPhoto != null) updates['friendPhoto'] = friendPhoto;
      if (friendRating != null) updates['friendRating'] = friendRating;
      if (isOnline != null) updates['isOnline'] = isOnline;

      if (updates.isNotEmpty) {
        await _getFriendsCollection(userId).doc(friendUserId).update(updates);
      }
    } catch (e) {
      debugPrint('Update friend info error: $e');
      rethrow;
    }
  }

  /// Update last played together timestamp
  Future<void> updateLastPlayedTogether(
      String userId, String friendUserId) async {
    try {
      final batch = _firestore.batch();

      batch.update(
        _getFriendsCollection(userId).doc(friendUserId),
        {'lastPlayedTogether': FieldValue.serverTimestamp()},
      );

      batch.update(
        _getFriendsCollection(friendUserId).doc(userId),
        {'lastPlayedTogether': FieldValue.serverTimestamp()},
      );

      await batch.commit();
    } catch (e) {
      debugPrint('Update last played together error: $e');
      rethrow;
    }
  }

  /// Get online friends
  Stream<List<Friend>> getOnlineFriendsStream(String userId) {
    return _getFriendsCollection(userId)
        .where('isOnline', isEqualTo: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Friend.fromFirestore(doc)).toList());
  }

  /// Block user (remove as friend and prevent future requests)
  /// Note: Full blocking would require a separate blocked users collection
  Future<void> blockUser(String userId, String blockedUserId) async {
    try {
      // Remove from friends if they are friends
      await removeFriend(userId, blockedUserId);

      // Reject any pending requests
      final pendingRequests = await _getFriendRequestsCollection(userId)
          .where('fromUserId', isEqualTo: blockedUserId)
          .where('status', isEqualTo: 'pending')
          .get();

      final batch = _firestore.batch();
      for (var doc in pendingRequests.docs) {
        batch.update(doc.reference, {
          'status': 'rejected',
          'respondedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();

      // In production, add to a 'blockedUsers' subcollection
    } catch (e) {
      debugPrint('Block user error: $e');
      rethrow;
    }
  }
}
