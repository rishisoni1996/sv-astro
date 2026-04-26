import 'package:flutter/foundation.dart';
import 'package:flutter_app/modules/users/models/user.dart';
import 'package:flutter_app/modules/users/repositories/user_repository.dart';

class UserProvider extends ChangeNotifier {
  final UserRepository _repo = UserRepository();

  User? _user;
  User? get user => _user;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  void setUser(User user) {
    _user = user;
    notifyListeners();
  }

  void clearUser() {
    _user = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Fetch the current user. Returns true on success, false otherwise.
  /// On 401, the global Dio interceptor will rotate tokens and retry — so a
  /// false return here means refresh failed and the user is being routed back
  /// to /welcome by the session-expired dialog.
  Future<bool> fetchMe() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _repo.getMe();
      if (res != null && res.statusCode == 200 && res.data != null) {
        _user = res.data;
        return true;
      }
      _errorMessage = res?.message ?? 'Failed to load profile';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
