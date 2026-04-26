import 'package:flutter_app/modules/users/models/user.dart';

/// Payload of every auth endpoint that returns a session
/// (`/auth/register`, `/auth/login/email`, `/auth/google`, `/auth/apple`,
/// `/auth/refresh`).
class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final int tokenExpires;
  final User user;

  const AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenExpires,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['accessToken'] as String? ?? '',
      refreshToken: json['refreshToken'] as String? ?? '',
      tokenExpires: json['tokenExpires'] as int? ?? 0,
      user: User.fromJson(
        (json['user'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }
}
