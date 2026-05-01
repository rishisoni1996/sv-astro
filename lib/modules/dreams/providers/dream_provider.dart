import 'package:flutter/foundation.dart';
import 'package:flutter_app/modules/dreams/models/dream.dart';
import 'package:flutter_app/modules/dreams/repositories/dream_repository.dart';

class DreamProvider extends ChangeNotifier {
  final DreamRepository _repo = DreamRepository();

  List<Dream> _dreams = const [];
  List<Dream> get dreams => _dreams;

  DreamsFilter _filter = DreamsFilter.all;
  DreamsFilter get filter => _filter;

  String? _search;
  String? get search => _search;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isCreating = false;
  bool get isCreating => _isCreating;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  int _total = 0;
  int get total => _total;

  Dream? _lastCreated;
  Dream? get lastCreated => _lastCreated;

  Future<void> load({
    DreamsFilter? filter,
    String? search,
  }) async {
    if (filter != null) _filter = filter;
    if (search != null) _search = search.isEmpty ? null : search;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await _repo.list(
        filter: _filter,
        search: _search,
        page: 1,
        limit: 50,
      );
      if (res != null && res.statusCode == 200 && res.data != null) {
        _dreams = res.data!.data;
        _total = res.data!.total;
      } else {
        _errorMessage = res?.message ?? 'Failed to load dreams';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Dream?> create({
    String? title,
    required String content,
    required List<String> typeTags,
    required List<String> emotionTags,
  }) async {
    _isCreating = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await _repo.create(
        title: title,
        content: content,
        typeTags: typeTags,
        emotionTags: emotionTags,
      );
      if (res != null &&
          (res.statusCode == 200 || res.statusCode == 201) &&
          res.data != null) {
        _lastCreated = res.data;
        _dreams = [res.data!, ..._dreams];
        _total += 1;
        return res.data;
      }
      _errorMessage = res?.message ?? 'Failed to save dream';
      return null;
    } finally {
      _isCreating = false;
      notifyListeners();
    }
  }

  Future<bool> delete(String id) async {
    final res = await _repo.delete(id);
    if (res != null && (res.statusCode == 200 || res.statusCode == 204)) {
      _dreams = _dreams.where((d) => d.id != id).toList();
      _total = (_total - 1).clamp(0, 1 << 30);
      notifyListeners();
      return true;
    }
    _errorMessage = res?.message ?? 'Failed to delete dream';
    notifyListeners();
    return false;
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }
}
