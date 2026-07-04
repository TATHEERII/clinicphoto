// ignore_for_file: await_only_futures, no_leading_underscores_for_local_identifiers

class PwaInstallPrompt {
  const PwaInstallPrompt._();

  static Object? _pendingPrompt;

  static void capture(Object prompt) {
    _pendingPrompt = prompt;
  }

  static Future<bool> prompt() async {
    final prompt = _pendingPrompt;
    if (prompt == null) return false;
    try {
      await prompt;
      _pendingPrompt = null;
      return true;
    } catch (_e) {
      return false;
    }
  }

  static bool get isAvailable => _pendingPrompt != null;
}
