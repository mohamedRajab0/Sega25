import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'campaign_attribution.dart';
import 'growth_analytics.dart';

/// Anonymous install identity + retention measurement.
///
/// Every install gets a random id stored on the device. It lets us join events
/// from the same player across sessions without asking for a name or an email,
/// and it powers the D1/D7 retention events:
///
/// * `install`       - first launch ever on this device.
/// * `app_open`      - first launch of each local day (deduplicated by id).
/// * `retention_d1`  - opened again exactly one day after the first launch.
/// * `retention_d7`  - opened again exactly seven days after the first launch.
///
/// The raw `app_open` events also carry a `day` index, so the full retention
/// curve can be rebuilt later if needed.
class RetentionTracker {
  RetentionTracker._();

  static const String _installKey = 'growth_install_id_v1';
  static const String _firstDayKey = 'growth_first_day_v1';

  static String? _installId;
  static String? _firstDay;

  /// The anonymous id of this install, or null before [start] finishes.
  static String? get installId => _installId;

  /// The local day (`yyyy-MM-dd`) of the first launch on this device.
  static String? get firstDay => _firstDay;

  /// Loads (or creates) the anonymous install id and records today's open.
  ///
  /// Never throws: analytics must not stop the game from launching.
  static Future<void> start({String? inviteCode}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final today = dayKey(now);

      var installId = prefs.getString(_installKey);
      var firstDay = prefs.getString(_firstDayKey);
      final isNewInstall = installId == null;

      if (installId == null) {
        installId = _generateInstallId();
        await prefs.setString(_installKey, installId);
      }
      if (firstDay == null) {
        firstDay = today;
        await prefs.setString(_firstDayKey, firstDay);
      }

      _installId = installId;
      _firstDay = firstDay;
      GrowthAnalytics.instance.setInstallId(installId);

      final acquisition = await CampaignAttribution.init();
      GrowthAnalytics.instance.setAcquisition(acquisition);

      final day = daysBetween(firstDay, today);
      if (isNewInstall) {
        GrowthAnalytics.instance.log(
          'install',
          eventId: 'install_$installId',
          data: {
            'first_day': firstDay,
            if (inviteCode != null) 'invite': inviteCode,
          },
        );
      }

      GrowthAnalytics.instance.log(
        'app_open',
        eventId: 'app_open_${installId}_$today',
        data: {
          'day': day,
          'first_day': firstDay,
          'new_install': isNewInstall,
          if (inviteCode != null) 'invite': inviteCode,
        },
      );

      if (day == 1) {
        GrowthAnalytics.instance.log(
          'retention_d1',
          eventId: 'retention_d1_$installId',
          data: {'first_day': firstDay},
        );
      }
      if (day == 7) {
        GrowthAnalytics.instance.log(
          'retention_d7',
          eventId: 'retention_d7_$installId',
          data: {'first_day': firstDay},
        );
      }
    } catch (error) {
      if (kDebugMode) {
        debugPrint('RetentionTracker: $error');
      }
    }
  }

  /// Formats a local date as `yyyy-MM-dd`.
  static String dayKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-$month-$day';
  }

  /// Whole days between two `yyyy-MM-dd` values (safe across DST changes).
  static int daysBetween(String firstDay, String currentDay) {
    final first = _parseDay(firstDay);
    final current = _parseDay(currentDay);
    if (first == null || current == null) return 0;
    return DateTime.utc(current.year, current.month, current.day)
        .difference(DateTime.utc(first.year, first.month, first.day))
        .inDays;
  }

  static DateTime? _parseDay(String value) {
    final parts = value.split('-');
    if (parts.length != 3) return null;
    return DateTime(
      int.tryParse(parts[0]) ?? 0,
      int.tryParse(parts[1]) ?? 0,
      int.tryParse(parts[2]) ?? 0,
    );
  }

  static String _generateInstallId() {
    Random random;
    try {
      random = Random.secure();
    } catch (_) {
      random = Random();
    }
    final buffer = StringBuffer();
    for (var i = 0; i < 16; i++) {
      buffer.write(random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}
