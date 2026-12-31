import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_user.dart';

/// Offline-first local authentication & session storage service backed by
/// [SharedPreferences] with salted SHA-256 password hashing.
///
/// NOTE: Designed for local/demo authentication without a remote backend.
/// Swap this implementation for a server/OAuth provider in production.
class AuthService {
  const AuthService({
    this.sessionDuration = const Duration(days: 7),
  });

  final Duration sessionDuration;

  static const String _usersKey = 'translia_auth_users';
  static const String _sessionKey = 'translia_auth_session';

  static final Random _random = Random.secure();

  String _generateRandomHex(int byteLength) {
    final bytes = List<int>.generate(byteLength, (_) => _random.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  String _hashPassword(String password, String salt) {
    final input = utf8.encode('$salt::$password');
    return sha256.convert(input).toString();
  }

  Future<List<Map<String, dynamic>>> _readUsers(SharedPreferences prefs) async {
    final raw = prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return <Map<String, dynamic>>[];
    return decoded
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<AuthSession> _createAndSaveSession(
    SharedPreferences prefs,
    AuthUser user, {
    bool isGuest = false,
  }) async {
    final now = DateTime.now();
    final session = AuthSession(
      user: user,
      token: _generateRandomHex(24),
      signedInAt: now,
      expiresAt: now.add(sessionDuration),
      isGuest: isGuest,
    );
    await prefs.setString(_sessionKey, jsonEncode(session.toJson()));
    return session;
  }

  /// Registers a new local user, hashes the password with a random salt, and
  /// immediately starts an active session.
  Future<AuthSession> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = name.trim();
    final users = await _readUsers(prefs);

    final alreadyExists = users.any(
      (entry) => (entry['email'] as String?)?.toLowerCase() == normalizedEmail,
    );
    if (alreadyExists) {
      throw const AuthException(
        'An account with this email already exists. Please sign in.',
      );
    }

    final salt = _generateRandomHex(16);
    final user = AuthUser(
      id: _generateRandomHex(12),
      name: trimmedName,
      email: normalizedEmail,
      createdAt: DateTime.now(),
    );

    users.add(<String, dynamic>{
      ...user.toJson(),
      'salt': salt,
      'passwordHash': _hashPassword(password, salt),
    });

    await prefs.setString(_usersKey, jsonEncode(users));
    return _createAndSaveSession(prefs, user);
  }

  /// Authenticates an existing local user and persists a fresh session.
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final normalizedEmail = email.trim().toLowerCase();
    final users = await _readUsers(prefs);

    Map<String, dynamic>? matched;
    for (final entry in users) {
      if ((entry['email'] as String?)?.toLowerCase() == normalizedEmail) {
        matched = entry;
        break;
      }
    }

    if (matched == null) {
      throw const AuthException('Invalid email or password.');
    }

    final salt = matched['salt'] as String? ?? '';
    final expectedHash = matched['passwordHash'] as String? ?? '';
    final actualHash = _hashPassword(password, salt);

    if (actualHash != expectedHash) {
      throw const AuthException('Invalid email or password.');
    }

    final user = AuthUser.fromJson(matched);
    return _createAndSaveSession(prefs, user);
  }

  /// Creates and persists a lightweight guest session.
  Future<AuthSession> continueAsGuest() async {
    final prefs = await SharedPreferences.getInstance();
    final guestUser = AuthUser(
      id: 'guest-${_generateRandomHex(6)}',
      name: 'Guest',
      email: 'guest@local.translia',
      createdAt: DateTime.now(),
    );
    return _createAndSaveSession(prefs, guestUser, isGuest: true);
  }

  /// Restores the saved session if present and unexpired; otherwise clears it.
  Future<AuthSession?> restoreSession({DateTime? now}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_sessionKey);
      if (raw == null || raw.isEmpty) return null;

      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        await prefs.remove(_sessionKey);
        return null;
      }

      final session = AuthSession.fromJson(Map<String, dynamic>.from(decoded));
      if (session.isExpired(now: now)) {
        await prefs.remove(_sessionKey);
        return null;
      }
      return session;
    } catch (_) {
      return null;
    }
  }

  /// Clears the active session while keeping registered accounts intact.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
