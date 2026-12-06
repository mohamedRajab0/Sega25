import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'web_launch.dart';

/// Room invitations and lightweight sharing.
///
/// The web build accepts `?room=CODE` so a WhatsApp link can drop a friend
/// straight into the host's room without typing a code or creating an account.
class InviteService {
  static const String baseUrl = 'https://sega25-new.web.app';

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
    return '$baseUrl/?room=${code.toUpperCase()}';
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
