import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_app/modules/interpretations/models/interpretation.dart';
import 'package:flutter_app/modules/interpretations/repositories/interpretation_repository.dart';

/// Drives the dream-interpretation screen: triggers POST, then polls GET while
/// the backend's `status` is pending/processing.
class InterpretationProvider extends ChangeNotifier {
  final InterpretationRepository _repo = InterpretationRepository();

  static const Duration _pollInterval = Duration(seconds: 2);
  static const Duration _maxWait = Duration(seconds: 60);

  Interpretation? _interpretation;
  Interpretation? get interpretation => _interpretation;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Timer? _pollTimer;
  DateTime? _pollStarted;
  bool _disposed = false;

  /// Trigger generation and poll until status is terminal. Idempotent — if an
  /// interpretation already exists the backend returns it unchanged.
  Future<void> startFor(String dreamId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final res = await _repo.trigger(dreamId);
    if (_disposed) return;
    final is2xx =
        res != null && res.statusCode >= 200 && res.statusCode < 300;
    if (is2xx && res.data != null) {
      _interpretation = res.data;
      if (_interpretation!.isTerminal) {
        _isLoading = false;
        notifyListeners();
        return;
      }
      _startPolling(dreamId);
    } else {
      _errorMessage = res?.message ?? 'Failed to start interpretation';
      _isLoading = false;
      notifyListeners();
    }
  }

  void _startPolling(String dreamId) {
    _pollTimer?.cancel();
    _pollStarted = DateTime.now();
    _pollTimer = Timer.periodic(_pollInterval, (_) => _poll(dreamId));
    notifyListeners();
  }

  Future<void> _poll(String dreamId) async {
    if (_disposed) return;
    final started = _pollStarted;
    if (started != null && DateTime.now().difference(started) > _maxWait) {
      _pollTimer?.cancel();
      _errorMessage =
          'This is taking longer than expected. Pull to refresh in a moment.';
      _isLoading = false;
      notifyListeners();
      return;
    }

    final res = await _repo.get(dreamId);
    if (_disposed) return;
    final is2xx =
        res != null && res.statusCode >= 200 && res.statusCode < 300;
    if (is2xx && res.data != null) {
      _interpretation = res.data;
      if (_interpretation!.isTerminal) {
        _pollTimer?.cancel();
        _isLoading = false;
      }
      notifyListeners();
    }
  }

  /// Stop polling without clearing the current interpretation.
  void stop() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _pollTimer?.cancel();
    super.dispose();
  }
}
