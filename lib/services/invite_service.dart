import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'web_launch.dart';

/// Room invitations and lightweight sharing.
///
/// The web build accepts `?room=CODE` so a WhatsApp link can drop a friend
/// straight into the host's room without typing a code or creating an account.
class InviteService {
  static const String baseUrl = 'https://sega25.web.app';

  /// Room codes never contain these characters (I/O/0/1) to avoid confusion.
  static const String _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  static String? _pendingRoom;

  /// The invite code captured from the launch URL, if any.
  static String? get pendingRoom => _pendingRoom;

  /// Reads and validates the invite code from the browser URL.
  static String? captureFromLaunchUrl() {
    final code = normalizeCode(roomCodeFromLaunchUrl());
    if (code != null) {
      _pendingRoom = code;
      if (kDebugMode) {
        debugPrint('InviteService: captured room $code');
      }
    }
    return code;
  }

  /// Normalizes a user-entered or URL-provided room code.
  static String? normalizeCode(String? raw) {
    if (raw == null) return null;
    final code = raw.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toUpperCase();
    if (code.length != 6) return null;
    for (final char in code.split('')) {
      if (!_codeAlphabet.contains(char)) return null;
    }
    return code;
  }

  /// Consumes the pending invite exactly once (used by the main menu).
  static String? takePendingRoom() {
    final code = _pendingRoom;
    _pendingRoom = null;
    return code;
  }

  static void clearPendingRoom() {
    _pendingRoom = null;
  }

  /// Called after a successful join: drop the pending invite and clean the URL.
  static void onJoined() {
    _pendingRoom = null;
    clearRoomQueryFromUrl();
  }

  static String roomLink(String code) {
    final uri = Uri.parse(baseUrl).replace(queryParameters: {
      'room': code.toUpperCase(),
      'utm_source': 'player_share',
      'utm_medium': 'whatsapp',
      'utm_campaign': 'room_invite',
    });
    return uri.toString();
  }

  /// General "share the game" link, tagged for campaign attribution.
  static String appLink({
    String source = 'player_share',
    String medium = 'whatsapp',
    String campaign = 'organic',
    String? ref,
  }) {
    final uri = Uri.parse(baseUrl).replace(queryParameters: {
      'utm_source': source,
      'utm_medium': medium,
      'utm_campaign': campaign,
      if (ref != null && ref.isNotEmpty) 'ref': ref,
    });
    return uri.toString();
  }

  /// Opens WhatsApp with the message prefilled. Returns false when the
  /// platform refused to launch it so callers can fall back to the clipboard.
  static Future<bool> shareOnWhatsApp(String text) async {
    final uri = Uri.parse('https://wa.me/?text=${Uri.encodeComponent(text)}');
    try {
      return await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (error) {
      debugPrint('InviteService: WhatsApp launch failed: $error');
      return false;
    }
  }
}
