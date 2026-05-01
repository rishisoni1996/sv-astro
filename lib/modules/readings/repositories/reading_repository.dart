import 'package:flutter_app/modules/readings/models/reading.dart';
import 'package:flutter_app/utils/api_utils/api_client.dart';
import 'package:flutter_app/utils/api_utils/base_response.dart';

class ReadingRepository {
  final ApiClient _client = ApiClient.instance();

  Future<BaseResponse<Reading>?> daily() {
    return _client.get<Reading>(
      ApiConsts.readingsDailyAPI,
      mapper: Reading.fromJson,
    );
  }

  Future<BaseResponse<Reading>?> pull() {
    return _client.post<Reading>(
      ApiConsts.readingsPullAPI,
      const {},
      mapper: Reading.fromJson,
    );
  }

  Future<BaseResponse<List<Reading>>?> list() {
    return _client.get<List<Reading>>(
      ApiConsts.readingsAPI,
      listMapper: (l) => l
          .whereType<Map<String, dynamic>>()
          .map(Reading.fromJson)
          .toList(),
    );
  }

  Future<BaseResponse<Reading>?> save(String id) {
    return _client.patch<Reading>(
      ApiConsts.readingSaveAPI(id),
      const {},
      mapper: Reading.fromJson,
    );
  }

  Future<BaseResponse?> delete(String id) {
    return _client.delete(ApiConsts.readingByIdAPI(id));
  }
}
