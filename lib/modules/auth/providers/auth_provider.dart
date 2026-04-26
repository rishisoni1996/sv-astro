import 'package:flutter/foundation.dart';
import 'package:flutter_app/modules/auth/models/auth_response.dart';
import 'package:flutter_app/modules/auth/repositories/auth_repository.dart';
import 'package:flutter_app/utils/shared_preferences_utils/share_preferences_utils.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repo = AuthRepository();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  AuthResponse? _lastAuth;
  AuthResponse? get lastAuth => _lastAuth;

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> register({
    required String email,
    required String name,
    required String password,
  }) async {
    return _runAuth(() => _repo.register(
          email: email,
          name: name,
          password: password,
        ));
  }

  Future<bool> loginWithEmail({
    required String email,
    required String password,
  }) async {
    return _runAuth(() => _repo.loginWithEmail(
          email: email,
          password: password,
        ));
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();
    try {
      final refreshToken =
          SharedPrefUtil.getString(SharedPrefEnum.REFRESH_TOKEN);
      if (refreshToken != null && refreshToken.isNotEmpty) {
        // Best-effort: even if the call fails we still clear local session.
        await _repo.logout(refreshToken: refreshToken);
      }
    } catch (_) {
      // Ignore — local cleanup is what matters for sign-out UX.
    } finally {
      await _repo.clearSession();
      _lastAuth = null;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> _runAuth(
      Future<dynamic> Function() call) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await call();
      if (res == null) {
        _errorMessage = 'Network error. Please try again.';
        return false;
      }
      final isSuccess = res.statusCode == 200 || res.statusCode == 201;
      if (!isSuccess || res.data == null) {
        _errorMessage = res.message;
        return false;
      }
      final auth = res.data as AuthResponse;
      _lastAuth = auth;
      await _repo.persistSession(auth);
      return true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
