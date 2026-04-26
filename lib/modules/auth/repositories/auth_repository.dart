import 'package:flutter_app/modules/auth/models/auth_response.dart';
import 'package:flutter_app/utils/api_utils/api_client.dart';
import 'package:flutter_app/utils/api_utils/base_response.dart';
import 'package:flutter_app/utils/shared_preferences_utils/share_preferences_utils.dart';

class AuthRepository {
  final ApiClient _client = ApiClient.instance();

  Future<BaseResponse<AuthResponse>?> register({
    required String email,
    required String name,
    required String password,
  }) {
    return _client.post<AuthResponse>(
      ApiConsts.authRegisterAPI,
      {
        'email': email,
        'name': name,
        'password': password,
      },
      mapper: AuthResponse.fromJson,
    );
  }

  Future<BaseResponse<AuthResponse>?> loginWithEmail({
    required String email,
    required String password,
  }) {
    return _client.post<AuthResponse>(
      ApiConsts.authLoginEmailAPI,
      {
        'email': email,
        'password': password,
      },
      mapper: AuthResponse.fromJson,
    );
  }

  Future<BaseResponse?> logout({required String refreshToken}) {
    return _client.post(
      ApiConsts.authLogoutAPI,
      {'refreshToken': refreshToken},
    );
  }

  /// Persist tokens + login flag to [SharedPrefUtil].
  /// Call this after every successful auth response (register/login/refresh).
  Future<void> persistSession(AuthResponse auth) async {
    await SharedPrefUtil.save(SharedPrefEnum.USER_TOKEN, auth.accessToken);
    await SharedPrefUtil.save(SharedPrefEnum.REFRESH_TOKEN, auth.refreshToken);
    await SharedPrefUtil.save(
      SharedPrefEnum.TOKEN_EXPIRES,
      auth.tokenExpires.toString(),
    );
    await SharedPrefUtil.save(SharedPrefEnum.IS_LOGGED_IN, true);
  }

  /// Clear every auth-related shared-prefs key.
  Future<void> clearSession() async {
    await SharedPrefUtil.save(SharedPrefEnum.IS_LOGGED_IN, false);
    await SharedPrefUtil.remove(SharedPrefEnum.USER_TOKEN);
    await SharedPrefUtil.remove(SharedPrefEnum.REFRESH_TOKEN);
    await SharedPrefUtil.remove(SharedPrefEnum.TOKEN_EXPIRES);
    await SharedPrefUtil.remove(SharedPrefEnum.USER_DATA);
  }
}
