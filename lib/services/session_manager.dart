import 'dart:convert';

import '../models/user_model.dart';
import 'local_storage_service.dart';

class SessionManager {
  const SessionManager({
    required this.storage,
    this.storageKey = 'sd_current_user',
  });

  final LocalStorageService storage;
  final String storageKey;

  Future<AuthUser?> loadUser() async {
    final raw = await storage.getString(storageKey);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Stored user session must be a JSON object.');
    }
    return AuthUser.fromJson(decoded);
  }

  Future<void> saveUser(AuthUser user) async {
    final saved = await storage.saveString(
      storageKey,
      jsonEncode(user.toJson()),
    );
    if (!saved) throw StateError('Could not save the user session.');
  }

  Future<void> clear() => storage.remove(storageKey);
}
