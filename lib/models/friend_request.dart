import 'package:cloud_firestore/cloud_firestore.dart';

/// Status of a friend request
enum FriendRequestStatus {
  pending,
  accepted,
  rejected,
  cancelled,
}

/// Friend request model
class FriendRequest {
  final String requestId;
  final String fromUserId;
  final String toUserId;
  final String fromUserName;
  final String? fromUserPhoto;
  final FriendRequestStatus status;
  final DateTime createdAt;
  final DateTime? respondedAt;

  FriendRequest({
    required this.requestId,
    required this.fromUserId,
    required this.toUserId,
    required this.fromUserName,
    this.fromUserPhoto,
    this.status = FriendRequestStatus.pending,
    DateTime? createdAt,
    this.respondedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Create from Firestore document
  factory FriendRequest.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return FriendRequest(
      requestId: doc.id,
      fromUserId: data['fromUserId'] ?? '',
      toUserId: data['toUserId'] ?? '',
      fromUserName: data['fromUserName'] ?? '',
      fromUserPhoto: data['fromUserPhoto'],
      status: _statusFromString(data['status']),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      respondedAt: (data['respondedAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'fromUserName': fromUserName,
      'fromUserPhoto': fromUserPhoto,
      'status': status.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'respondedAt':
          respondedAt != null ? Timestamp.fromDate(respondedAt!) : null,
    };
  }

  /// Parse status from string
  static FriendRequestStatus _statusFromString(String? status) {
    switch (status) {
      case 'accepted':
        return FriendRequestStatus.accepted;
      case 'rejected':
        return FriendRequestStatus.rejected;
      case 'cancelled':
        return FriendRequestStatus.cancelled;
      default:
        return FriendRequestStatus.pending;
    }
  }

  /// Create a copy with updated fields
  FriendRequest copyWith({
    String? requestId,
    String? fromUserId,
    String? toUserId,
    String? fromUserName,
    String? fromUserPhoto,
    FriendRequestStatus? status,
    DateTime? createdAt,
    DateTime? respondedAt,
  }) {
    return FriendRequest(
      requestId: requestId ?? this.requestId,
      fromUserId: fromUserId ?? this.fromUserId,
      toUserId: toUserId ?? this.toUserId,
      fromUserName: fromUserName ?? this.fromUserName,
      fromUserPhoto: fromUserPhoto ?? this.fromUserPhoto,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      respondedAt: respondedAt ?? this.respondedAt,
    );
  }
}

/// Friend relationship model
class Friend {
  final String friendId;
  final String userId;
  final String friendUserId;
  final String friendName;
  final String? friendPhoto;
  final int friendRating;
  final bool isOnline;
  final DateTime addedAt;
  final DateTime? lastPlayedTogether;

  Friend({
    required this.friendId,
    required this.userId,
    required this.friendUserId,
    required this.friendName,
    this.friendPhoto,
    this.friendRating = 1200,
    this.isOnline = false,
    DateTime? addedAt,
    this.lastPlayedTogether,
  }) : addedAt = addedAt ?? DateTime.now();

  /// Create from Firestore document
  factory Friend.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Friend(
      friendId: doc.id,
      userId: data['userId'] ?? '',
      friendUserId: data['friendUserId'] ?? '',
      friendName: data['friendName'] ?? '',
      friendPhoto: data['friendPhoto'],
      friendRating: data['friendRating'] ?? 1200,
      isOnline: data['isOnline'] ?? false,
      addedAt: (data['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastPlayedTogether: (data['lastPlayedTogether'] as Timestamp?)?.toDate(),
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'friendUserId': friendUserId,
      'friendName': friendName,
      'friendPhoto': friendPhoto,
      'friendRating': friendRating,
      'isOnline': isOnline,
      'addedAt': Timestamp.fromDate(addedAt),
      'lastPlayedTogether': lastPlayedTogether != null
          ? Timestamp.fromDate(lastPlayedTogether!)
          : null,
    };
  }

  /// Create a copy with updated fields
  Friend copyWith({
    String? friendId,
    String? userId,
    String? friendUserId,
    String? friendName,
    String? friendPhoto,
    int? friendRating,
    bool? isOnline,
    DateTime? addedAt,
    DateTime? lastPlayedTogether,
  }) {
    return Friend(
      friendId: friendId ?? this.friendId,
      userId: userId ?? this.userId,
      friendUserId: friendUserId ?? this.friendUserId,
      friendName: friendName ?? this.friendName,
      friendPhoto: friendPhoto ?? this.friendPhoto,
      friendRating: friendRating ?? this.friendRating,
      isOnline: isOnline ?? this.isOnline,
      addedAt: addedAt ?? this.addedAt,
      lastPlayedTogether: lastPlayedTogether ?? this.lastPlayedTogether,
    );
  }
}
