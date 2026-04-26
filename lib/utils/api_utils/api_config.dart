/// Single source of truth for the Lumen backend base URL.
///
/// Swap [baseUrl] to point at your environment:
/// - iOS simulator: `http://localhost:3000/api/v1`
/// - Android emulator: `http://10.0.2.2:3000/api/v1`
/// - Tunnel (ngrok / cloudflared): `https://your-tunnel.ngrok-free.app/api/v1`
/// - Staging / Production: `https://your-domain.com/api/v1`
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = "http://localhost:3000/api/v1";

  static const int connectionTimeoutSeconds = 30;
}
