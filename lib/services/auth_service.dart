import 'dart:convert';
import 'dart:math';

import '../models/user_model.dart';
import 'local_storage_service.dart';
import 'session_manager.dart';

export '../models/user_model.dart' show AuthUser;

/// Manages OTP generation, registered-number lookup, and session persistence
/// via `SharedPreferences`.
class AuthService {
  static const _registeredUsersKey = 'sd_registered_users';

  AuthService({LocalStorageService? storage, SessionManager? sessionManager})
    : _storage = storage ?? GetStorageService(),
      _sessionManager =
          sessionManager ??
          SessionManager(storage: storage ?? GetStorageService());

  final LocalStorageService _storage;
  final SessionManager _sessionManager;

  /// Generates a random 6-digit OTP string (`100000`–`999999`).
  String generateRandomOtp() {
    final random = Random.secure();
    final code = 100000 + random.nextInt(900000);
    return code.toString();
  }

  /// Normalizes phone input for consistent lookup keys.
  String normalizePhone(String phone) {
    return phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
  }

  Future<Map<String, dynamic>> _loadUsersMap() async {
    final raw = await _storage.getString(_registeredUsersKey);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Registered users must be a JSON object.');
    }
    return decoded;
  }

  /// Returns an existing [AuthUser] if [phone] was previously registered.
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

  /// Finds a registered [AuthUser] by [email] for account recovery.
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

  /// Saves a new or updated [AuthUser] and marks them as logged in.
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
    await _sessionManager.saveUser(stored);
    return stored;
  }

  /// Logs in an already-registered user by [phone].
  Future<AuthUser?> loginExistingUser(String phone) async {
    final existing = await findRegisteredUser(phone);
    if (existing == null) return null;
    await _sessionManager.saveUser(existing);
    return existing;
  }

  /// Returns the currently logged-in user, if any.
  Future<AuthUser?> getCurrentUser() async {
    return _sessionManager.loadUser();
  }

  /// Clears the active session while keeping registered users in storage.
  Future<void> signOut() async {
    await _sessionManager.clear();
  }
}
