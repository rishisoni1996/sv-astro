import 'package:flutter_app/modules/interpretations/models/interpretation.dart';
import 'package:flutter_app/utils/api_utils/api_client.dart';
import 'package:flutter_app/utils/api_utils/base_response.dart';

class InterpretationRepository {
  final ApiClient _client = ApiClient.instance();

  Future<BaseResponse<Interpretation>?> trigger(String dreamId) {
    return _client.post<Interpretation>(
      ApiConsts.dreamInterpretationAPI(dreamId),
      const {},
      mapper: Interpretation.fromJson,
    );
  }

  Future<BaseResponse<Interpretation>?> get(String dreamId) {
    return _client.get<Interpretation>(
      ApiConsts.dreamInterpretationAPI(dreamId),
      mapper: Interpretation.fromJson,
    );
  }
}
