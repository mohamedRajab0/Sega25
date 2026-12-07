import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Lightweight growth analytics.
///
/// Events are written to the `events` collection as they happen. This is
/// deliberately minimal: it gives us the invite/retention funnel today, and can
/// be swapped for Firebase Analytics/GA4 without touching the call sites.
class GrowthAnalytics {
  GrowthAnalytics._();

  static final GrowthAnalytics instance = GrowthAnalytics._();

  static const String appVersion = '1.2.4';

  final String _sessionId =
      '${DateTime.now().millisecondsSinceEpoch}-${Random().nextInt(1 << 20)}';

  String? _installId;

  Map<String, String> _acquisition = const {};

  /// Anonymous, device-local id shared by every event from this install.
  ///
  /// It contains no personal data and is only used to join events from the same
  /// player across sessions (D1/D7 retention, returning players).
  String? get installId => _installId;

  void setInstallId(String value) {
    _installId = value;
  }

  /// First-touch campaign, attached to every event as `acq_*` fields.
  void setAcquisition(Map<String, String> value) {
    _acquisition = value;
  }

  /// Fire-and-forget so UI actions never wait on analytics.
  ///
  /// [eventId] makes the write idempotent: online matches use the room code so
  /// the host and the guest do not count the same match twice. Firestore rules
  /// only allow creates, so the second client's write is rejected harmlessly.
  void log(String event, {Map<String, dynamic>? data, String? eventId}) {
    if (kDebugMode) {
      debugPrint('analytics: $event ${data ?? ''}');
    }
    _write(event, data, eventId);
  }

  Future<void> _write(
      String event, Map<String, dynamic>? data, String? eventId) async {
    try {
      final payload = <String, dynamic>{
        'event': event,
        'session': _sessionId,
        'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
        'version': appVersion,
        if (_installId != null) 'installId': _installId,
        for (final entry in _acquisition.entries) 'acq_${entry.key}': entry.value,
        'createdAt': FieldValue.serverTimestamp(),
      };
      if (data != null) payload.addAll(data);
      final collection =
          FirebaseFirestore.instance.collection('events');
      if (eventId != null) {
        await collection.doc(eventId).set(payload);
      } else {
        await collection.add(payload);
      }
    } catch (_) {
      // Analytics must never break gameplay.
    }
  }
}
