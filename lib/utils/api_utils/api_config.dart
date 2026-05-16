/// Single source of truth for the Lumen backend base URL.
///
/// Swap [baseUrl] to point at your environment:
/// - iOS simulator: `http://localhost:3000/api/v1`
/// - Android emulator: `http://10.0.2.2:3000/api/v1`
/// - Real device on LAN: `http://<your-mac-lan-ip>:3000/api/v1` (same Wi-Fi)
/// - Tunnel (ngrok / cloudflared): `https://your-tunnel.ngrok-free.app/api/v1`
/// - Staging / Production: `https://your-domain.com/api/v1`
class ApiConfig {
  ApiConfig._();

  static const String baseUrl = "http://192.168.31.160:3000/api/v1";

  static const int connectionTimeoutSeconds = 30;
}
