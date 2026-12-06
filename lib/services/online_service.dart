import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';
import '../models/game_state.dart';

enum OnlineErrorCode {
  roomNotFound,
  roomFull,
  cannotJoinOwn,
  unavailable,
}

class OnlineException implements Exception {
  final OnlineErrorCode code;
  const OnlineException(this.code);

  @override
  String toString() => 'OnlineException(${code.name})';
}

/// A typed view of a Firestore room document.
class RoomInfo {
  final String id;
  final String status;
  final GameState state;
  final String? hostId;
  final String? hostName;
  final String? guestId;
  final String? guestName;
  final bool hostOnline;
  final bool guestOnline;
  final bool isPublic;
  final String? leftBy;
  final DateTime? updatedAt;

  /// Last heartbeat received from each player. A stalled value means the tab
  /// was closed or lost its connection, even if the boolean still says online.
  final DateTime? hostSeenAt;
  final DateTime? guestSeenAt;

  const RoomInfo({
    required this.id,
    required this.status,
    required this.state,
    this.hostId,
    this.hostName,
    this.guestId,
    this.guestName,
    this.hostOnline = false,
    this.guestOnline = false,
    this.isPublic = false,
    this.leftBy,
    this.updatedAt,
    this.hostSeenAt,
    this.guestSeenAt,
  });

  bool get isWaiting => status == 'waiting';
  bool get isPlaying => status == 'playing';
  bool get isFinished => status == 'finished';
  bool get isAbandoned => status == 'abandoned';
  bool get hasOpponent => isPlaying || isFinished || isAbandoned;

  String? nameFor({required bool host}) => host ? hostName : guestName;

  factory RoomInfo.fromSnapshot(
      DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data() ?? const <String, dynamic>{};
    final rawState = data['state'];
    final state = rawState is Map
        ? GameState.fromMap(Map<String, dynamic>.from(rawState))
        : GameState();
    final timestamp = data['updatedAt'];
    return RoomInfo(
      id: snapshot.id,
      status: (data['status'] ?? 'waiting').toString(),
      state: state,
      hostId: data['hostId']?.toString(),
      hostName: data['hostName']?.toString(),
      guestId: data['guestId']?.toString(),
      guestName: data['guestName']?.toString(),
      hostOnline: data['hostOnline'] == true,
      guestOnline: data['guestOnline'] == true,
      isPublic: data['visibility'] == 'public',
      leftBy: data['leftBy']?.toString(),
      updatedAt: timestamp is Timestamp ? timestamp.toDate() : null,
      hostSeenAt: data['hostSeenAt'] is Timestamp
          ? (data['hostSeenAt'] as Timestamp).toDate()
          : null,
      guestSeenAt: data['guestSeenAt'] is Timestamp
          ? (data['guestSeenAt'] as Timestamp).toDate()
          : null,
    );
  }
}

class OnlineService {
  FirebaseFirestore? _db;
  bool _inited = false;

  /// No `I`, `O`, `0` or `1`: they are hard to tell apart in Arabic UI fonts.
  static const String _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  static const int _codeLength = 6;
  final Random _random = Random.secure();

  String _newRoomCode() => List.generate(
        _codeLength,
        (_) => _codeAlphabet[_random.nextInt(_codeAlphabet.length)],
      ).join();

  Future<void> _ensureInit() async {
    if (_inited) return;
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    }
    _db = FirebaseFirestore.instance;
    _inited = true;
  }

  /// Create a game room and mark the host as online.
  Future<String> createRoom(
    GameState state, {
    String? hostId,
    String? hostName,
    String? hostPhoto,
    int? hostRating,
    bool isPublic = false,
  }) async {
    await _ensureInit();

    final data = <String, dynamic>{
      'state': state.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'status': 'waiting', // waiting, playing, finished, abandoned
      'visibility': isPublic ? 'public' : 'private',
      'hostOnline': true,
      'hostSeenAt': FieldValue.serverTimestamp(),
      'guestOnline': false,
    };

    if (hostId != null) {
      data['hostId'] = hostId;
      data['hostName'] = hostName ?? 'Guest';
      data['hostPhoto'] = hostPhoto;
      data['hostRating'] = hostRating;
      data['players'] = {
        'host': hostId,
      };
    }

    // Short human-friendly code. The transaction makes sure a collision can
    // never overwrite somebody else's room.
    for (int attempt = 0; attempt < 6; attempt++) {
      final code = _newRoomCode();
      final ref = _db!.collection('rooms').doc(code);
      final created = await _db!.runTransaction<bool>((tx) async {
        final snap = await tx.get(ref);
        if (snap.exists) return false;
        tx.set(ref, data);
        return true;
      });
      if (created) return code;
    }
    throw const OnlineException(OnlineErrorCode.unavailable);
  }

  /// Join a waiting room atomically.
  ///
  /// Throws [OnlineException] when the room is missing, already full, or when
  /// the same identity tries to join its own room. This prevents the previous
  /// race where two guests could overwrite each other or join a live match.
  Future<void> joinRoom(
    String roomId, {
    String? guestId,
    String? guestName,
    String? guestPhoto,
    int? guestRating,
  }) async {
    await _ensureInit();
    final ref = _db!.collection('rooms').doc(roomId);

    // Returning an outcome instead of throwing inside the transaction keeps
    // the error intact on web, where the Firestore wrapper may replace a
    // thrown Dart error with a generic transaction failure.
    final outcome = await _db!.runTransaction<String>((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) return 'notFound';
      final data = snap.data() ?? const <String, dynamic>{};
      final status = (data['status'] ?? 'waiting').toString();
      final existingGuest = data['guestId']?.toString();
      final hostId = data['hostId']?.toString();

      if (guestId != null && hostId == guestId) return 'own';
      if (status != 'waiting') return 'full';
      if (existingGuest != null &&
          existingGuest.isNotEmpty &&
          existingGuest != guestId) {
        return 'full';
      }

      final updates = <String, dynamic>{
        'status': 'playing',
        'updatedAt': FieldValue.serverTimestamp(),
        'guestOnline': true,
        'guestSeenAt': FieldValue.serverTimestamp(),
      };
      if (guestId != null) {
        updates['guestId'] = guestId;
        updates['guestName'] = guestName ?? 'Guest';
        updates['guestPhoto'] = guestPhoto;
        updates['guestRating'] = guestRating;
        updates['players.guest'] = guestId;
      }
      tx.update(ref, updates);
      return 'ok';
    });

    switch (outcome) {
      case 'notFound':
        throw const OnlineException(OnlineErrorCode.roomNotFound);
      case 'own':
        throw const OnlineException(OnlineErrorCode.cannotJoinOwn);
      case 'full':
        throw const OnlineException(OnlineErrorCode.roomFull);
    }
  }

  /// Streams the full room (state + presence + status).
  Stream<RoomInfo> watchRoom(String roomId) async* {
    await _ensureInit();
    yield* _db!
        .collection('rooms')
        .doc(roomId)
        .snapshots()
        .map(RoomInfo.fromSnapshot);
  }

  /// One-shot room read used to recover after a write conflict.
  Future<RoomInfo?> fetchRoom(String roomId) async {
    await _ensureInit();
    final snap = await _db!.collection('rooms').doc(roomId).get();
    if (!snap.exists) return null;
    return RoomInfo.fromSnapshot(snap);
  }

  /// Finds a fresh public room that still has an open guest seat.
  ///
  /// Results are ordered by [updatedAt] so a live host (heartbeat every 20s)
  /// stays at the top and rooms abandoned by closed tabs sink below them. This
  /// avoids stale rooms crowding out fresh ones as the queue grows.
  Future<RoomInfo?> findOpenPublicRoom({
    String? excludeHostId,
    Duration maxAge = const Duration(seconds: 90),
  }) async {
    await _ensureInit();
    final snapshot = await _db!
        .collection('rooms')
        .where('visibility', isEqualTo: 'public')
        .where('status', isEqualTo: 'waiting')
        .orderBy('updatedAt', descending: true)
        .limit(20)
        .get();

    final now = DateTime.now();
    final fresh = <RoomInfo>[];
    for (final doc in snapshot.docs) {
      final info = RoomInfo.fromSnapshot(doc);
      if (!info.isWaiting) continue;
      if (info.hostId == null || info.hostId!.isEmpty) continue;
      if (excludeHostId != null && info.hostId == excludeHostId) continue;
      if (info.guestId != null && info.guestId!.isNotEmpty) continue;
      final seen = info.hostSeenAt ?? info.updatedAt;
      if (seen == null || now.difference(seen) > maxAge) continue;
      fresh.add(info);
    }

    fresh.sort((a, b) {
      final aSeen = a.hostSeenAt ??
          a.updatedAt ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final bSeen = b.hostSeenAt ??
          b.updatedAt ??
          DateTime.fromMillisecondsSinceEpoch(0);
      return bSeen.compareTo(aSeen);
    });
    return fresh.isEmpty ? null : fresh.first;
  }

  /// Backwards-compatible state-only stream.
  Stream<GameState> joinRoomStream(String roomId) async* {
    await _ensureInit();
    yield* _db!
        .collection('rooms')
        .doc(roomId)
        .snapshots()
        .map((snap) => RoomInfo.fromSnapshot(snap).state);
  }

  /// State + player identity stream.
  Stream<Map<String, dynamic>> getRoomStream(String roomId) async* {
    await _ensureInit();
    yield* _db!.collection('rooms').doc(roomId).snapshots().map((snap) {
      return snap.data() ?? {};
    });
  }

  /// Writes a new state only if the remote revision still matches
  /// [expectedRevision]. Returns `false` when another player wrote first.
  Future<bool> pushState(
    String roomId,
    GameState state, {
    int? expectedRevision,
  }) async {
    await _ensureInit();
    final ref = _db!.collection('rooms').doc(roomId);

    return _db!.runTransaction<bool>((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) return false;
      final data = snap.data() ?? const <String, dynamic>{};
      final rawState = data['state'];
      if (expectedRevision != null && rawState is Map) {
        final remote = GameState.fromMap(Map<String, dynamic>.from(rawState));
        if (remote.revision != expectedRevision) return false;
      }
      final isFinished = state.phase.name == 'ended';
      tx.set(
        ref,
        {
          'state': state.toMap(),
          'updatedAt': FieldValue.serverTimestamp(),
          if (isFinished) 'status': 'finished',
          if (isFinished) 'finishedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      return true;
    });
  }

  /// Updates a player's presence flag.
  Future<void> setPresence(
    String roomId, {
    required bool isHost,
    required bool online,
  }) async {
    await _ensureInit();
    final field = isHost ? 'hostOnline' : 'guestOnline';
    final seenField = isHost ? 'hostSeenAt' : 'guestSeenAt';
    try {
      await _db!.collection('rooms').doc(roomId).set(
        {
          field: online,
          if (online) seenField: FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (_) {
      // Presence is best-effort; never block gameplay on it.
    }
  }

  Future<void> updateRoomStatus(String roomId, String status) async {
    await _ensureInit();
    await _db!.collection('rooms').doc(roomId).update({
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Called when a player leaves. Deletes an unstarted room; marks a live
  /// match as abandoned so the opponent sees a clear message instead of a
  /// frozen board.
  Future<void> leaveRoom(
    String roomId, {
    required bool isHost,
  }) async {
    await _ensureInit();
    final ref = _db!.collection('rooms').doc(roomId);
    try {
      await _db!.runTransaction<void>((tx) async {
        final snap = await tx.get(ref);
        if (!snap.exists) return;
        final data = snap.data() ?? const <String, dynamic>{};
        final status = (data['status'] ?? 'waiting').toString();
        if (status == 'waiting' && isHost) {
          tx.delete(ref);
          return;
        }
        if (status == 'finished') {
          tx.set(
            ref,
            {
              (isHost ? 'hostOnline' : 'guestOnline'): false,
              'updatedAt': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true),
          );
          return;
        }
        tx.set(
          ref,
          {
            'status': 'abandoned',
            'leftBy': isHost ? 'host' : 'guest',
            (isHost ? 'hostOnline' : 'guestOnline'): false,
            'updatedAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );
      });
    } catch (_) {
      // Leaving should never trap the user in an error dialog.
    }
  }

  Future<void> deleteRoom(String roomId) async {
    await _ensureInit();
    await _db!.collection('rooms').doc(roomId).delete();
  }

  /// Get available rooms (for future matchmaking UI).
  Stream<List<Map<String, dynamic>>> getAvailableRooms(
      {int limit = 20}) async* {
    await _ensureInit();
    yield* _db!
        .collection('rooms')
        .where('status', isEqualTo: 'waiting')
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList());
  }

  /// Create friend challenge room.
  Future<String> createFriendChallenge({
    required String hostId,
    required String hostName,
    required String friendId,
    String? hostPhoto,
    int? hostRating,
  }) async {
    await _ensureInit();
    final ref = _db!.collection('rooms').doc();

    await ref.set({
      'state': GameState().toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'status': 'waiting',
      'visibility': 'private',
      'hostId': hostId,
      'hostName': hostName,
      'hostPhoto': hostPhoto,
      'hostRating': hostRating,
      'invitedFriendId': friendId,
      'type': 'friend_challenge',
      'hostOnline': true,
      'guestOnline': false,
      'players': {
        'host': hostId,
      },
    });

    return ref.id;
  }
}
