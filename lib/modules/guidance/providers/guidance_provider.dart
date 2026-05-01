import 'package:flutter/foundation.dart';
import 'package:flutter_app/modules/guidance/models/daily_guidance.dart';
import 'package:flutter_app/modules/guidance/models/sign_reveal.dart';
import 'package:flutter_app/modules/guidance/repositories/guidance_repository.dart';

class GuidanceProvider extends ChangeNotifier {
  final GuidanceRepository _repo = GuidanceRepository();

  DailyGuidance? _daily;
  DailyGuidance? get daily => _daily;

  List<SignReveal> _reveals = const [];
  List<SignReveal> get reveals => _reveals;

  bool _dailyLoading = false;
  bool get dailyLoading => _dailyLoading;

  bool _revealsLoading = false;
  bool get revealsLoading => _revealsLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> loadDaily() async {
    _dailyLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await _repo.daily();
      if (res != null && res.statusCode == 200 && res.data != null) {
        _daily = res.data;
      } else {
        _errorMessage = res?.message ?? 'Failed to load guidance';
      }
    } finally {
      _dailyLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadReveals() async {
    _revealsLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await _repo.signReveals();
      if (res != null && res.statusCode == 200 && res.data != null) {
        _reveals = res.data!;
      } else {
        _errorMessage = res?.message ?? 'Failed to load reveals';
      }
    } finally {
      _revealsLoading = false;
      notifyListeners();
    }
  }

  /// Force-regenerate sign reveals (e.g. after the user changes their birth chart).
  Future<bool> regenerateReveals() async {
    _revealsLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await _repo.regenerateSignReveals();
      // NestJS defaults POST handlers to 201; accept both.
      if (res != null &&
          (res.statusCode == 200 || res.statusCode == 201) &&
          res.data != null) {
        _reveals = res.data!;
        return true;
      }
      _errorMessage = res?.message ?? 'Failed to regenerate';
      return false;
    } finally {
      _revealsLoading = false;
      notifyListeners();
    }
  }
}
