import 'package:flutter_app/modules/interpretations/models/dream_symbol.dart';
import 'package:flutter_app/modules/patterns/models/patterns_data.dart';
import 'package:flutter_app/utils/api_utils/api_client.dart';
import 'package:flutter_app/utils/api_utils/base_response.dart';

class PatternsRepository {
  final ApiClient _client = ApiClient.instance();

  Future<BaseResponse<PatternsData>?> get() {
    return _client.get<PatternsData>(
      ApiConsts.patternsAPI,
      mapper: PatternsData.fromJson,
    );
  }

  Future<BaseResponse<List<DreamSymbol>>?> topSymbols() {
    return _client.get<List<DreamSymbol>>(
      ApiConsts.patternsSymbolsAPI,
      listMapper: (list) => list
          .whereType<Map<String, dynamic>>()
          .map(DreamSymbol.fromJson)
          .toList(),
    );
  }
}
