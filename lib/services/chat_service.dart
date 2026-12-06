import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';
import '../models/chat_message.dart';

/// Real-time chat for online rooms.
///
/// The chat lives in the room document (`rooms/{roomId}.chat`) so it shares
/// the existing room permissions and needs no extra collection or index.
/// Sends run in a transaction so concurrent messages from both players are
/// merged, and the array is trimmed to the newest [maxMessagesToShow] items.
class ChatService {
  FirebaseFirestore? _db;
  bool _inited = false;
  final Random _random = Random();

  static const int maxMessageLength = 300;
  static const int maxMessagesToShow = 120;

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

  /// Streams the room's chat, oldest message first.
  Stream<List<ChatMessage>> watchMessages(String roomId) async* {
    await _ensureInit();
    yield* _db!.collection('rooms').doc(roomId).snapshots().map((snapshot) {
      final data = snapshot.data() ?? const <String, dynamic>{};
      final messages = ChatMessage.listFrom(data['chat']);
      if (messages.length <= maxMessagesToShow) return messages;
      return messages.sublist(messages.length - maxMessagesToShow);
    });
  }

  /// Appends a message to the room chat.
  ///
  /// Returns `true` when the message was written. Empty/oversized messages are
  /// ignored instead of being sent.
  Future<bool> sendMessage({
    required String roomId,
    required String senderId,
    required String senderName,
    required String text,
    required String color,
  }) async {
    final cleanText = _cleanText(text);
    if (cleanText.isEmpty) return false;

    await _ensureInit();
    final now = DateTime.now().toUtc();
    final message = ChatMessage(
      id: '${now.microsecondsSinceEpoch}-${_random.nextInt(1 << 20)}',
      senderId: senderId,
      senderName: _cleanText(senderName),
      text: cleanText,
      color: color == 'red' ? 'red' : 'gold',
      createdAt: now,
    );

    final ref = _db!.collection('rooms').doc(roomId);
    await _db!.runTransaction<void>((tx) async {
      final snapshot = await tx.get(ref);
      if (!snapshot.exists) {
        throw StateError('Room $roomId no longer exists');
      }
      final data = snapshot.data() ?? const <String, dynamic>{};
      final existing = ChatMessage.listFrom(data['chat']);
      final updated = <ChatMessage>[...existing, message];
      final trimmed = updated.length > maxMessagesToShow
          ? updated.sublist(updated.length - maxMessagesToShow)
          : updated;
      tx.update(ref, {
        'chat': trimmed.map((entry) => entry.toMap()).toList(),
      });
    });
    return true;
  }

  String _cleanText(String value) {
    final withoutControls =
        value.replaceAll(RegExp(r'[\u0000-\u001F\u007F]'), ' ');
    final collapsed = withoutControls.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (collapsed.length <= maxMessageLength) return collapsed;
    return collapsed.substring(0, maxMessageLength);
  }
}
