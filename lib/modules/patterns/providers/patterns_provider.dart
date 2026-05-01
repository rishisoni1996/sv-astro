import 'package:flutter/foundation.dart';
import 'package:flutter_app/modules/patterns/models/patterns_data.dart';
import 'package:flutter_app/modules/patterns/repositories/patterns_repository.dart';

class PatternsProvider extends ChangeNotifier {
  final PatternsRepository _repo = PatternsRepository();

  PatternsData? _data;
  PatternsData? get data => _data;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await _repo.get();
      if (res != null && res.statusCode == 200 && res.data != null) {
        _data = res.data;
      } else {
        _errorMessage = res?.message ?? 'Failed to load patterns';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
