// ignore_for_file: avoid_web_libraries_in_flutter
import 'dart:js_util' as js_util;

/// Thin bridge to the small install script in `web/index.html`.
///
/// Browsers fire `beforeinstallprompt` only when the app is installable and the
/// user is on a supported browser. We keep that event around and trigger it
/// from an explicit button, which is both clearer and more discoverable than
/// the browser's random mini-infobar.
class PwaInstall {
  static bool get isStandalone {
    try {
      final value = js_util.callMethod<Object?>(
        js_util.globalThis,
        'segaIsStandalone',
        const <Object?>[],
      );
      return value == true;
    } catch (_) {
      return false;
    }
  }

  static bool get canPrompt {
    try {
      final value =
          js_util.getProperty<Object?>(js_util.globalThis, 'segaCanInstall');
      return value == true;
    } catch (_) {
      return false;
    }
  }

  static Future<String> prompt() async {
    try {
      final result = js_util.callMethod<Object?>(
        js_util.globalThis,
        'segaInstallApp',
        const <Object?>[],
      );
      if (result == null) return 'unavailable';
      final outcome = await js_util.promiseToFuture<String>(result);
      return outcome;
    } catch (_) {
      return 'error';
    }
  }
}
