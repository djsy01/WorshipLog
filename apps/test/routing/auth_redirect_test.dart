import 'package:flutter_test/flutter_test.dart';
import 'package:worship_log/features/auth/auth_redirect.dart';
import 'package:worship_log/features/auth/providers/auth_provider.dart';

void main() {
  test('Unknown authentication redirects to the splash screen', () {
    for (final path in ['/login', '/home', '/contis/123']) {
      expect(authRedirect(AuthStatus.unknown, path), '/splash');
    }
  });

  test('Unauthenticated users can visit auth routes only', () {
    for (final path in ['/home', '/splash', '/contis/123']) {
      expect(authRedirect(AuthStatus.unauthenticated, path), '/login');
    }
    for (final path in ['/login', '/register']) {
      expect(authRedirect(AuthStatus.unauthenticated, path), isNull);
    }
  });

  test('Authenticated users leave auth routes and can visit other routes', () {
    for (final path in ['/login', '/register']) {
      expect(authRedirect(AuthStatus.authenticated, path), '/home');
    }
    for (final path in ['/home', '/contis/123']) {
      expect(authRedirect(AuthStatus.authenticated, path), isNull);
    }
  });
}
