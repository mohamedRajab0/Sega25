// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

/// Reads `?room=CODE` (or `?code=CODE`) from the browser URL.
String? roomCodeFromLaunchUrl() {
  try {
    final uri = Uri.base;
    return uri.queryParameters['room'] ?? uri.queryParameters['code'];
  } catch (_) {
    return null;
  }
}

/// Removes the invite parameters from the address bar after a successful join
/// so refreshing the page doesn't try to join a room that is already playing.
void clearRoomQueryFromUrl() {
  try {
    final uri = Uri.base;
    if (!uri.queryParameters.containsKey('room') &&
        !uri.queryParameters.containsKey('code')) {
      return;
    }
    final clean = Uri(
      scheme: uri.scheme,
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
      path: uri.path.isEmpty ? '/' : uri.path,
    );
    html.window.history.replaceState(null, '', clean.toString());
  } catch (_) {}
}
