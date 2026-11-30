import 'providers/auth_provider.dart';

String? authRedirect(AuthStatus status, String path) {
  final isAuthRoute = path == '/login' || path == '/register';
  return switch (status) {
    AuthStatus.unknown => '/splash',
    AuthStatus.unauthenticated when !isAuthRoute => '/login',
    AuthStatus.authenticated when isAuthRoute => '/home',
    _ => null,
  };
}
