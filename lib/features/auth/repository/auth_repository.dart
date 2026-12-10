import 'dart:convert';
import 'dart:math';

import '../../../core/services/storage_service.dart';
import '../models/user_model.dart';

abstract interface class AuthRepository {
  String generateRandomOtp();
  Future<AuthUser?> findRegisteredUser(String phone);
  Future<AuthUser?> findRegisteredUserByEmail(String email);
  Future<AuthUser> registerAndLogin(AuthUser user);
  Future<AuthUser?> loginExistingUser(String phone);
  Future<AuthUser?> getCurrentUser();
  Future<void> signOut();
}

/// Manages OTP generation, registered-user lookup, and active session
/// persistence via `GetStorageService`.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository({LocalStorageService? storage})
    : _storage = storage ?? GetStorageService();

  static const String _registeredUsersKey = 'sd_registered_users';
  static const String _sessionKey = 'sd_current_user';

  final LocalStorageService _storage;

  @override
  String generateRandomOtp() {
    final random = Random.secure();
    return (100000 + random.nextInt(900000)).toString();
  }

  String normalizePhone(String phone) =>
      phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');

  Future<Map<String, dynamic>> _loadUsersMap() async {
    final raw = await _storage.getString(_registeredUsersKey);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Registered users must be a JSON object.');
    }
    return decoded;
  }

  @override
  Future<AuthUser?> findRegisteredUser(String phone) async {
    final normalized = normalizePhone(phone);
    final users = await _loadUsersMap();
    final entry = users[normalized];
    if (entry is Map<String, dynamic>) {
      return AuthUser.fromJson(entry);
    }
    if (entry != null) {
      throw const FormatException('Registered user must be a JSON object.');
    }
    return null;
  }

  @override
  Future<AuthUser?> findRegisteredUserByEmail(String email) async {
    final target = email.trim().toLowerCase();
    if (target.isEmpty) return null;
    final users = await _loadUsersMap();
    for (final value in users.values) {
      if (value is! Map<String, dynamic>) {
        throw const FormatException('Registered user must be a JSON object.');
      }
      final user = AuthUser.fromJson(value);
      if (user.email.trim().toLowerCase() == target) {
        return user;
      }
    }
    return null;
  }

  Future<void> _saveSession(AuthUser user) async {
    final saved = await _storage.saveString(
      _sessionKey,
      jsonEncode(user.toJson()),
    );
    if (!saved) throw StateError('Could not save the user session.');
  }

  @override
  Future<AuthUser> registerAndLogin(AuthUser user) async {
    final normalized = normalizePhone(user.phone);
    final stored = user.copyWith(phone: normalized);
    final users = await _loadUsersMap();
    users[normalized] = stored.toJson();
    final saved = await _storage.saveString(
      _registeredUsersKey,
      jsonEncode(users),
    );
    if (!saved) throw StateError('Could not save registered user information.');
    await _saveSession(stored);
    return stored;
  }

  @override
  Future<AuthUser?> loginExistingUser(String phone) async {
    final existing = await findRegisteredUser(phone);
    if (existing == null) return null;
    await _saveSession(existing);
    return existing;
  }

  @override
  Future<AuthUser?> getCurrentUser() async {
    final raw = await _storage.getString(_sessionKey);
    if (raw == null || raw.isEmpty) return null;
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Stored user session must be a JSON object.');
    }
    return AuthUser.fromJson(decoded);
  }

  @override
  Future<void> signOut() => _storage.remove(_sessionKey);
}
