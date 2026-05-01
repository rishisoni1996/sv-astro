import 'package:flutter_app/modules/subscriptions/models/subscription.dart';
import 'package:flutter_app/modules/subscriptions/models/subscription_plan.dart';
import 'package:flutter_app/utils/api_utils/api_client.dart';
import 'package:flutter_app/utils/api_utils/base_response.dart';

class SubscriptionRepository {
  final ApiClient _client = ApiClient.instance();

  Future<BaseResponse<List<SubscriptionPlan>>?> plans() {
    return _client.get<List<SubscriptionPlan>>(
      ApiConsts.subscriptionsPlansAPI,
      listMapper: (l) => l
          .whereType<Map<String, dynamic>>()
          .map(SubscriptionPlan.fromJson)
          .toList(),
    );
  }

  Future<BaseResponse<Subscription>?> me() {
    return _client.get<Subscription>(
      ApiConsts.subscriptionsMeAPI,
      mapper: Subscription.fromJson,
    );
  }

  /// Validate an IAP receipt and activate the subscription.
  Future<BaseResponse<Subscription>?> validate({
    required String provider, // apple | google | stripe
    required String receiptToken,
    required String planId,
  }) {
    return _client.post<Subscription>(
      ApiConsts.subscriptionsValidateAPI,
      {
        'provider': provider,
        'receiptToken': receiptToken,
        'planId': planId,
      },
      mapper: Subscription.fromJson,
    );
  }

  Future<BaseResponse<Subscription>?> restore({
    required String provider, // apple | google
    required String receiptToken,
  }) {
    return _client.post<Subscription>(
      ApiConsts.subscriptionsRestoreAPI,
      {
        'provider': provider,
        'receiptToken': receiptToken,
      },
      mapper: Subscription.fromJson,
    );
  }

  Future<BaseResponse?> cancel() {
    return _client.delete(ApiConsts.subscriptionsMeAPI);
  }
}
