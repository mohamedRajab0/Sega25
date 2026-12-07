import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// First-touch campaign attribution for shared links.
///
/// Campaign links look like:
/// `https://sega25.web.app/?utm_source=tiktok&utm_medium=social&utm_campaign=launch`
///
/// The first campaign a device arrives from is stored locally and attached to
/// every analytics event as `acq_source`, `acq_medium`, `acq_campaign` and
/// `acq_ref`. Keeping the first touch means later visits do not overwrite the
/// channel that actually brought the player.
class CampaignAttribution {
  CampaignAttribution._();

  static const String _prefsKey = 'growth_acquisition_v1';

  static Map<String, String> _values = const {};

  /// The stored first-touch campaign, empty when the app was opened directly.
  static Map<String, String> get values => _values;

  static Future<Map<String, String>> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefsKey);
      if (saved != null && saved.isNotEmpty) {
        final decoded = jsonDecode(saved);
        if (decoded is Map) {
          _values = decoded.map(
            (key, value) => MapEntry(key.toString(), value.toString()),
          );
          return _values;
        }
      }

      if (!kIsWeb) return _values;

      final query = Uri.base.queryParameters;
      final captured = <String, String>{
        if (_clean(query['utm_source']) != null)
          'source': _clean(query['utm_source'])!,
        if (_clean(query['utm_medium']) != null)
          'medium': _clean(query['utm_medium'])!,
        if (_clean(query['utm_campaign']) != null)
          'campaign': _clean(query['utm_campaign'])!,
        if (_clean(query['ref']) != null) 'ref': _clean(query['ref'])!,
      };
      if (captured.isEmpty) return _values;

      _values = captured;
      await prefs.setString(_prefsKey, jsonEncode(_values));
      return _values;
    } catch (error) {
      if (kDebugMode) {
        debugPrint('CampaignAttribution: $error');
      }
      return _values;
    }
  }

  static String? _clean(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    // Keep Firestore field values small and avoid storing arbitrary long URLs.
    return trimmed.length > 80 ? trimmed.substring(0, 80) : trimmed;
  }
}
