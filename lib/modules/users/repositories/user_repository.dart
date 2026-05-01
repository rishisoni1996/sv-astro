import 'package:flutter_app/modules/users/models/birth_chart.dart';
import 'package:flutter_app/modules/users/models/user.dart';
import 'package:flutter_app/utils/api_utils/api_client.dart';
import 'package:flutter_app/utils/api_utils/base_response.dart';

class UserRepository {
  final ApiClient _client = ApiClient.instance();

  Future<BaseResponse<User>?> getMe() {
    return _client.get<User>(
      ApiConsts.usersMeAPI,
      mapper: User.fromJson,
    );
  }

  Future<BaseResponse<User>?> updateProfile({
    String? name,
    String? initials,
  }) {
    return _client.patch<User>(
      ApiConsts.usersMeAPI,
      {
        if (name != null) 'name': name,
        if (initials != null) 'initials': initials,
      },
      mapper: User.fromJson,
    );
  }

  Future<BaseResponse<BirthChart>?> getBirthChart() {
    return _client.get<BirthChart>(
      ApiConsts.usersBirthChartAPI,
      mapper: BirthChart.fromJson,
    );
  }

  /// Upsert (create or replace) the birth chart. Per backend, signs are
  /// auto-derived from onboarding steps 5+8, so this is only needed when the
  /// user explicitly edits their chart from settings.
  Future<BaseResponse<BirthChart>?> upsertBirthChart({
    required String sunSign,
    required String moonSign,
    required String risingSign,
    required String birthDate,
    String? birthTime,
    String? birthLocation,
  }) {
    return _client.put<BirthChart>(
      ApiConsts.usersBirthChartAPI,
      {
        'sunSign': sunSign,
        'moonSign': moonSign,
        'risingSign': risingSign,
        'birthDate': birthDate,
        if (birthTime != null) 'birthTime': birthTime,
        if (birthLocation != null) 'birthLocation': birthLocation,
      },
      mapper: BirthChart.fromJson,
    );
  }

  /// Submit one onboarding quiz step. `answer` is free-form JSON; the
  /// backend stores it as-is.
  Future<BaseResponse?> submitOnboardingStep(
    int step,
    Map<String, dynamic> answer,
  ) {
    return _client.post(
      ApiConsts.usersOnboardingAPI(step),
      {
        'step': step,
        'answer': answer,
      },
    );
  }
}
