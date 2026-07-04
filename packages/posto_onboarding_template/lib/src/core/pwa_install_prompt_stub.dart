class PwaInstallPrompt {
  const PwaInstallPrompt._();

  static void capture(Object prompt) {}
  static Future<bool> prompt() async => false;
  static bool get isAvailable => false;
}
