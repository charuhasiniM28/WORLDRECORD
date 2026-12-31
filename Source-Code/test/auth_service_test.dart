import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:translia/models/auth_user.dart';
import 'package:translia/providers/auth_controller.dart';
import 'package:translia/services/auth_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('AuthService', () {
    test('registers user, persists session, logs out, and logs back in',
        () async {
      const service = AuthService();

      final registered = await service.register(
        name: 'Hasini M',
        email: 'Hasini@Translia.app',
        password: 'password123',
      );
      expect(registered.user.name, 'Hasini M');
      expect(registered.user.email, 'hasini@translia.app');
      expect(registered.user.initials, 'HM');
      expect(registered.isGuest, isFalse);

      // Session persists across service instances
      final restored = await service.restoreSession();
      expect(restored, isNotNull);
      expect(restored!.user.email, 'hasini@translia.app');

      // Logout clears session while preserving registered account
      await service.logout();
      expect(await service.restoreSession(), isNull);

      // Login succeeds with matching password (case-insensitive email)
      final loggedIn = await service.login(
        email: 'hasini@translia.app',
        password: 'password123',
      );
      expect(loggedIn.user.name, 'Hasini M');
      expect(loggedIn.token, isNot(equals(registered.token)));
    });

    test('rejects duplicate email registration', () async {
      const service = AuthService();
      await service.register(
        name: 'User One',
        email: 'dup@translia.app',
        password: 'password123',
      );

      expect(
        () => service.register(
          name: 'User Two',
          email: 'DUP@translia.app',
          password: 'password456',
        ),
        throwsA(isA<AuthException>()),
      );
    });

    test('rejects wrong password and unknown email on login', () async {
      const service = AuthService();
      await service.register(
        name: 'Reader',
        email: 'reader@translia.app',
        password: 'password123',
      );

      expect(
        () => service.login(
          email: 'reader@translia.app',
          password: 'wrong-password',
        ),
        throwsA(isA<AuthException>()),
      );

      expect(
        () => service.login(
          email: 'missing@translia.app',
          password: 'password123',
        ),
        throwsA(isA<AuthException>()),
      );
    });

    test('clears expired session automatically', () async {
      const service = AuthService(sessionDuration: Duration(hours: 1));
      await service.register(
        name: 'Timer User',
        email: 'timer@translia.app',
        password: 'password123',
      );

      final future = DateTime.now().add(const Duration(hours: 2));
      expect(await service.restoreSession(now: future), isNull);
    });

    test('stores hashed password instead of plaintext', () async {
      const service = AuthService();
      await service.register(
        name: 'Secure User',
        email: 'secure@translia.app',
        password: 'MySuperSecretPassword!',
      );

      final prefs = await SharedPreferences.getInstance();
      final rawUsers = prefs.getString('translia_auth_users') ?? '';
      expect(rawUsers, isNot(contains('MySuperSecretPassword!')));
      expect(rawUsers, contains('passwordHash'));
      expect(rawUsers, contains('salt'));
    });
  });

  group('AuthController', () {
    test('handles register, logout, invalid login, valid login, and guest',
        () async {
      final controller = AuthController();
      await controller.initialize();
      expect(controller.isAuthenticated, isFalse);

      final regError = await controller.register(
        name: 'Anitha',
        email: 'anitha@translia.app',
        password: 'secret123',
      );
      expect(regError, isNull);
      expect(controller.isAuthenticated, isTrue);
      expect(controller.isGuest, isFalse);

      await controller.logout();
      expect(controller.isAuthenticated, isFalse);
      expect(controller.currentUser, isNull);

      final badLogin = await controller.login(
        email: 'anitha@translia.app',
        password: 'wrong',
      );
      expect(badLogin, 'Invalid email or password.');
      expect(controller.isAuthenticated, isFalse);

      final okLogin = await controller.login(
        email: 'anitha@translia.app',
        password: 'secret123',
      );
      expect(okLogin, isNull);
      expect(controller.isAuthenticated, isTrue);

      await controller.logout();
      await controller.continueAsGuest();
      expect(controller.isAuthenticated, isTrue);
      expect(controller.isGuest, isTrue);
    });
  });
}
