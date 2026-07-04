import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureDraftStorage {
  static const _draftKey = 'posto_signup_draft';
  final FlutterSecureStorage _storage;

  SecureDraftStorage({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  Future<void> saveDraft(Map<String, dynamic> draft) async {
    await _storage.write(key: _draftKey, value: jsonEncode(draft));
  }

  Future<Map<String, dynamic>?> getDraft() async {
    final raw = await _storage.read(key: _draftKey);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> clearDraft() async {
    await _storage.delete(key: _draftKey);
  }
}
