import 'package:flutter/foundation.dart';
import 'package:flutter_app/modules/readings/models/reading.dart';
import 'package:flutter_app/modules/readings/repositories/reading_repository.dart';

class ReadingProvider extends ChangeNotifier {
  final ReadingRepository _repo = ReadingRepository();

  Reading? _daily;
  Reading? get daily => _daily;

  /// The most recently-pulled (non-daily) reading the user is currently
  /// viewing on the meaning screen. May be null when no fresh pull is in flight.
  Reading? _current;
  Reading? get current => _current;

  List<Reading> _saved = const [];
  List<Reading> get saved => _saved;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isPulling = false;
  bool get isPulling => _isPulling;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> loadDaily() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await _repo.daily();
      final is2xx =
          res != null && res.statusCode >= 200 && res.statusCode < 300;
      if (is2xx && res.data != null) {
        _daily = res.data;
      } else {
        _errorMessage = res?.message ?? 'Failed to load daily card';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Reading?> pull() async {
    _isPulling = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await _repo.pull();
      final is2xx =
          res != null && res.statusCode >= 200 && res.statusCode < 300;
      if (is2xx && res.data != null) {
        _current = res.data;
        return res.data;
      }
      _errorMessage = is2xx
          ? 'Could not read the pulled card.'
          : (res?.message ?? 'Failed to pull a card');
      return null;
    } finally {
      _isPulling = false;
      notifyListeners();
    }
  }

  void setCurrent(Reading reading) {
    _current = reading;
    notifyListeners();
  }

  Future<void> loadSaved() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await _repo.list();
      final is2xx =
          res != null && res.statusCode >= 200 && res.statusCode < 300;
      if (is2xx && res.data != null) {
        _saved = res.data!;
      } else {
        _errorMessage = res?.message ?? 'Failed to load history';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveCurrent() async {
    final reading = _current;
    if (reading == null) return false;
    final res = await _repo.save(reading.id);
    final is2xx =
        res != null && res.statusCode >= 200 && res.statusCode < 300;
    if (is2xx && res.data != null) {
      _current = res.data;
      _saved = [res.data!, ..._saved.where((r) => r.id != res.data!.id)];
      notifyListeners();
      return true;
    }
    _errorMessage = res?.message ?? 'Failed to save';
    notifyListeners();
    return false;
  }
}
