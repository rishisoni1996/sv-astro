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
