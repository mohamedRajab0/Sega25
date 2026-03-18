import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';
import '../models/game_state.dart';

class OnlineService {
  FirebaseFirestore? _db;
  bool _inited = false;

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

  /// Create game room with authenticated user
  Future<String> createRoom(
    GameState state, {
    String? hostId,
    String? hostName,
    String? hostPhoto,
    int? hostRating,
  }) async {
    await _ensureInit();
    final ref = _db!.collection('rooms').doc();

    Map<String, dynamic> data = {
      'state': state.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'waiting', // waiting, playing, finished
    };

    if (hostId != null) {
      data['hostId'] = hostId;
      data['hostName'] = hostName;
      data['hostPhoto'] = hostPhoto;
      data['hostRating'] = hostRating;
      data['players'] = {
        'host': hostId,
      };
    }

    await ref.set(data);
    return ref.id;
  }

  /// Join room as guest
  Future<void> joinRoom(
    String roomId, {
    String? guestId,
    String? guestName,
    String? guestPhoto,
    int? guestRating,
  }) async {
    await _ensureInit();

    Map<String, dynamic> updates = {'status': 'playing'};

    if (guestId != null) {
      updates['guestId'] = guestId;
      updates['guestName'] = guestName;
      updates['guestPhoto'] = guestPhoto;
      updates['guestRating'] = guestRating;
      updates['players.guest'] = guestId;
    }

    await _db!.collection('rooms').doc(roomId).update(updates);
  }

  Stream<GameState> joinRoomStream(String roomId) async* {
    await _ensureInit();
    yield* _db!.collection('rooms').doc(roomId).snapshots().map((snap) {
      final data = snap.data() ?? {};
      final m = (data['state'] ?? {}) as Map<String, dynamic>;
      if (m.isEmpty) return GameState();
      return GameState.fromMap(Map<String, dynamic>.from(m));
    });
  }

  /// Get room data stream (includes player info)
  Stream<Map<String, dynamic>> getRoomStream(String roomId) async* {
    await _ensureInit();
    yield* _db!.collection('rooms').doc(roomId).snapshots().map((snap) {
      return snap.data() ?? {};
    });
  }

  Future<void> pushState(String roomId, GameState state) async {
    await _ensureInit();
    await _db!
        .collection('rooms')
        .doc(roomId)
        .set({'state': state.toMap()}, SetOptions(merge: true));
  }

  /// Update room status
  Future<void> updateRoomStatus(String roomId, String status) async {
    await _ensureInit();
    await _db!.collection('rooms').doc(roomId).update({'status': status});
  }

  /// Delete room (cleanup)
  Future<void> deleteRoom(String roomId) async {
    await _ensureInit();
    await _db!.collection('rooms').doc(roomId).delete();
  }

  /// Get available rooms (for matchmaking)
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

  /// Create friend challenge room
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
      'status': 'waiting',
      'hostId': hostId,
      'hostName': hostName,
      'hostPhoto': hostPhoto,
      'hostRating': hostRating,
      'invitedFriendId': friendId,
      'type': 'friend_challenge',
      'players': {
        'host': hostId,
      },
    });

    return ref.id;
  }
}
