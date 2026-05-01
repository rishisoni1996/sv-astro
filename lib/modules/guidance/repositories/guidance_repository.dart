import 'package:flutter_app/modules/guidance/models/daily_guidance.dart';
import 'package:flutter_app/modules/guidance/models/sign_reveal.dart';
import 'package:flutter_app/utils/api_utils/api_client.dart';
import 'package:flutter_app/utils/api_utils/base_response.dart';

class GuidanceRepository {
  final ApiClient _client = ApiClient.instance();

  Future<BaseResponse<DailyGuidance>?> daily() {
    return _client.get<DailyGuidance>(
      ApiConsts.guidanceDailyAPI,
      mapper: DailyGuidance.fromJson,
    );
  }

  Future<BaseResponse<List<SignReveal>>?> signReveals() {
    return _client.get<List<SignReveal>>(
      ApiConsts.guidanceSignRevealsAPI,
      listMapper: (l) => l
          .whereType<Map<String, dynamic>>()
          .map(SignReveal.fromJson)
          .toList(),
    );
  }

  Future<BaseResponse<List<SignReveal>>?> regenerateSignReveals() {
    return _client.post<List<SignReveal>>(
      ApiConsts.guidanceSignRevealsRegenerateAPI,
      const {},
      listMapper: (l) => l
          .whereType<Map<String, dynamic>>()
          .map(SignReveal.fromJson)
          .toList(),
    );
  }
}
