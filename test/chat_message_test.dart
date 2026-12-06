import 'package:flutter_test/flutter_test.dart';
import 'package:sega25_game/models/chat_message.dart';

void main() {
  test('parses chat messages and sorts them oldest first', () {
    final messages = ChatMessage.listFrom([
      {
        'id': 'b',
        'senderId': '2',
        'senderName': 'Gold',
        'text': 'second',
        'color': 'gold',
        'createdAt': '2026-01-01T10:01:00.000Z',
      },
      {
        'id': 'a',
        'senderId': '1',
        'senderName': 'Red',
        'text': 'first',
        'color': 'red',
        'createdAt': '2026-01-01T10:00:00.000Z',
      },
    ]);

    expect(messages.map((m) => m.text), ['first', 'second']);
    expect(messages.first.color, 'red');
    expect(messages.last.senderName, 'Gold');
  });

  test('ignores invalid and empty chat entries', () {
    final messages = ChatMessage.listFrom([
      'not a message',
      {'id': 'empty', 'text': '   '},
      {'id': 'ok', 'text': 'hello', 'color': 'gold'},
    ]);

    expect(messages, hasLength(1));
    expect(messages.single.text, 'hello');
  });
}
