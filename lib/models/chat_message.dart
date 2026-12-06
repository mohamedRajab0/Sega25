/// A single in-game chat message.
///
/// Messages are stored inside the Firestore room document in a `chat` array.
/// Keeping chat on the room document means it uses the same read/write
/// permission as the match itself and needs no extra collection or index.
class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String text;

  /// `red` or `gold`, matching the sender's side on the board.
  final String color;
  final DateTime? createdAt;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.color,
    this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'senderId': senderId,
        'senderName': senderName,
        'text': text,
        'color': color,
        'createdAt':
            (createdAt ?? DateTime.now().toUtc()).toIso8601String(),
      };

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    final rawDate = map['createdAt'];
    return ChatMessage(
      id: (map['id'] ?? '').toString(),
      senderId: (map['senderId'] ?? '').toString(),
      senderName: (map['senderName'] ?? '').toString(),
      text: (map['text'] ?? '').toString(),
      color: (map['color'] ?? 'gold').toString(),
      createdAt: rawDate is String ? DateTime.tryParse(rawDate) : null,
    );
  }

  /// Parses the raw `chat` field from a room document, oldest first.
  static List<ChatMessage> listFrom(dynamic raw) {
    if (raw is! List) return const [];
    final messages = <ChatMessage>[];
    for (final item in raw) {
      if (item is Map) {
        final message = ChatMessage.fromMap(Map<String, dynamic>.from(item));
        if (message.text.trim().isNotEmpty) messages.add(message);
      }
    }
    messages.sort((a, b) {
      final ad = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bd = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return ad.compareTo(bd);
    });
    return messages;
  }
}
