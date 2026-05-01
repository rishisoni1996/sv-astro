import 'package:flutter/foundation.dart';
import 'package:flutter_app/modules/subscriptions/models/subscription.dart';
import 'package:flutter_app/modules/subscriptions/models/subscription_plan.dart';
import 'package:flutter_app/modules/subscriptions/repositories/subscription_repository.dart';

class SubscriptionProvider extends ChangeNotifier {
  final SubscriptionRepository _repo = SubscriptionRepository();

  List<SubscriptionPlan> _plans = const [];
  List<SubscriptionPlan> get plans => _plans;

  Subscription? _subscription;
  Subscription? get subscription => _subscription;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isValidating = false;
  bool get isValidating => _isValidating;

  bool _isRestoring = false;
  bool get isRestoring => _isRestoring;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> loadPlans() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await _repo.plans();
      if (res != null && res.statusCode == 200 && res.data != null) {
        _plans = res.data!;
      } else {
        _errorMessage = res?.message ?? 'Failed to load plans';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMe() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await _repo.me();
      // 200 with data:null means "free, no trial".
      if (res != null && res.statusCode == 200) {
        _subscription = res.data;
      } else {
        _errorMessage = res?.message ?? 'Failed to load subscription';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> validate({
    required String provider,
    required String receiptToken,
    required String planId,
  }) async {
    _isValidating = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await _repo.validate(
        provider: provider,
        receiptToken: receiptToken,
        planId: planId,
      );
      // NestJS defaults POST handlers to 201; accept both.
      if (res != null &&
          (res.statusCode == 200 || res.statusCode == 201) &&
          res.data != null) {
        _subscription = res.data;
        return true;
      }
      _errorMessage = res?.message ?? 'Failed to validate purchase';
      return false;
    } finally {
      _isValidating = false;
      notifyListeners();
    }
  }

  Future<bool> restore({
    required String provider,
    required String receiptToken,
  }) async {
    _isRestoring = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await _repo.restore(
        provider: provider,
        receiptToken: receiptToken,
      );
      // NestJS defaults POST handlers to 201; accept both.
      if (res != null &&
          (res.statusCode == 200 || res.statusCode == 201) &&
          res.data != null) {
        _subscription = res.data;
        return true;
      }
      _errorMessage = res?.message ?? 'Nothing to restore';
      return false;
    } finally {
      _isRestoring = false;
      notifyListeners();
    }
  }

  Future<bool> cancel() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await _repo.cancel();
      if (res != null && (res.statusCode == 200 || res.statusCode == 204)) {
        // Backend keeps premium until expiresAt; refresh state.
        await loadMe();
        return true;
      }
      _errorMessage = res?.message ?? 'Failed to cancel';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
