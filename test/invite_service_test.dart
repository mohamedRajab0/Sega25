import 'package:flutter_test/flutter_test.dart';
import 'package:sega25_game/services/invite_service.dart';

void main() {
  group('InviteService', () {
    test('normalizes room codes typed with spaces or lowercase', () {
      expect(InviteService.normalizeCode(' byy-kmr '), 'BYYKMR');
      expect(InviteService.normalizeCode('qnmnyz'), 'QNMNYZ');
    });

    test('rejects incomplete or ambiguous room codes', () {
      expect(InviteService.normalizeCode(null), isNull);
      expect(InviteService.normalizeCode('ABC'), isNull);
      expect(InviteService.normalizeCode('BYYKM0'), isNull);
      expect(InviteService.normalizeCode('BYYKM1'), isNull);
      expect(InviteService.normalizeCode('BYYKMI'), isNull);
      expect(InviteService.normalizeCode('BYYKMO'), isNull);
    });

    test('builds the deep link used in WhatsApp invitations', () {
      expect(
        InviteService.roomLink('byykmr'),
        'https://sega25.web.app?room=BYYKMR'
        '&utm_source=player_share&utm_medium=whatsapp'
        '&utm_campaign=room_invite',
      );
    });

    test('builds a tagged app share link with a referral id', () {
      expect(
        InviteService.appLink(campaign: 'result', ref: 'abc123'),
        'https://sega25.web.app?utm_source=player_share'
        '&utm_medium=whatsapp&utm_campaign=result&ref=abc123',
      );
    });
  });
}
