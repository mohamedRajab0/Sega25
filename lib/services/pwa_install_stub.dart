/// Non-web fallback. The install button is only shown on the web.
class PwaInstall {
  static bool get isStandalone => true;

  static bool get canPrompt => false;

  static Future<String> prompt() async => 'unavailable';
}
