import 'package:flutter_app/modules/dreams/models/dream.dart';
import 'package:flutter_app/utils/api_utils/api_client.dart';
import 'package:flutter_app/utils/api_utils/base_response.dart';

enum DreamsFilter { all, week, month }

extension DreamsFilterX on DreamsFilter {
  String get value => switch (this) {
        DreamsFilter.all => 'all',
        DreamsFilter.week => 'week',
        DreamsFilter.month => 'month',
      };
}

class DreamRepository {
  final ApiClient _client = ApiClient.instance();

  Future<BaseResponse<Dream>?> create({
    String? title,
    required String content,
    required List<String> typeTags,
    required List<String> emotionTags,
    String? recordedAt,
  }) {
    return _client.post<Dream>(
      ApiConsts.dreamsAPI,
      {
        if (title != null && title.isNotEmpty) 'title': title,
        'content': content,
        'typeTags': typeTags,
        'emotionTags': emotionTags,
        if (recordedAt != null) 'recordedAt': recordedAt,
      },
      mapper: Dream.fromJson,
    );
  }

  Future<BaseResponse<DreamsPage>?> list({
    DreamsFilter filter = DreamsFilter.all,
    int page = 1,
    int limit = 20,
    String? search,
  }) {
    return _client.get<DreamsPage>(
      ApiConsts.dreamsAPI,
      queryParams: {
        'filter': filter.value,
        'page': page,
        'limit': limit,
        if (search != null && search.isNotEmpty) 'search': search,
      },
      mapper: DreamsPage.fromJson,
    );
  }

  Future<BaseResponse<Dream>?> getById(String id) {
    return _client.get<Dream>(
      ApiConsts.dreamByIdAPI(id),
      mapper: Dream.fromJson,
    );
  }

  Future<BaseResponse<Dream>?> update(
    String id, {
    String? title,
    String? content,
    List<String>? typeTags,
    List<String>? emotionTags,
  }) {
    return _client.patch<Dream>(
      ApiConsts.dreamByIdAPI(id),
      {
        if (title != null) 'title': title,
        if (content != null) 'content': content,
        if (typeTags != null) 'typeTags': typeTags,
        if (emotionTags != null) 'emotionTags': emotionTags,
      },
      mapper: Dream.fromJson,
    );
  }

  Future<BaseResponse?> delete(String id) {
    return _client.delete(ApiConsts.dreamByIdAPI(id));
  }
}
