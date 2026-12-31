import 'package:flutter/foundation.dart';

import '../models/auth_user.dart';
import '../services/auth_service.dart';

/// Holds and coordinates the active authentication session for Translia.
class AuthController extends ChangeNotifier {
  AuthController({AuthService? service})
      : _service = service ?? const AuthService();

  final AuthService _service;

  AuthSession? _session;
  bool _isInitialized = false;
  bool _isBusy = false;
  String? _errorMessage;

  AuthSession? get session => _session;
  AuthUser? get currentUser => _session?.user;
  bool get isAuthenticated => _session != null && !_session!.isExpired();
  bool get isGuest => _session?.isGuest ?? false;
  bool get isInitialized => _isInitialized;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  /// Restores a previously saved valid session on app startup.
  Future<void> initialize() async {
    _session = await _service.restoreSession();
    _isInitialized = true;
    notifyListeners();
  }

  /// Signs in with an existing email & password. Returns an error message on
  /// failure, or `null` when authentication succeeds.
  Future<String?> login({
    required String email,
    required String password,
  }) async {
    _setBusy(true);
    try {
      _session = await _service.login(email: email, password: password);
      _errorMessage = null;
      return null;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return e.message;
    } catch (_) {
      const fallback = 'Unable to sign in right now. Please try again.';
      _errorMessage = fallback;
      return fallback;
    } finally {
      _setBusy(false);
    }
  }

  /// Registers a new user and signs them in immediately. Returns an error
  /// message on failure, or `null` when registration succeeds.
  Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    _setBusy(true);
    try {
      _session = await _service.register(
        name: name,
        email: email,
        password: password,
      );
      _errorMessage = null;
      return null;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return e.message;
    } catch (_) {
      const fallback = 'Unable to create your account right now. Please try again.';
      _errorMessage = fallback;
      return fallback;
    } finally {
      _setBusy(false);
    }
  }

  /// Starts a local guest session without requiring credentials.
  Future<void> continueAsGuest() async {
    _setBusy(true);
    try {
      _session = await _service.continueAsGuest();
      _errorMessage = null;
    } finally {
      _setBusy(false);
    }
  }

  /// Clears the active session and notifies listeners.
  Future<void> logout() async {
    _setBusy(true);
    try {
      await _service.logout();
      _session = null;
      _errorMessage = null;
    } finally {
      _setBusy(false);
    }
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  void _setBusy(bool value) {
    _isBusy = value;
    notifyListeners();
  }
}
