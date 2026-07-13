import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/features/subscription/data/models/feature_access_model.dart';
import 'package:warsha_app/features/subscription/data/models/my_subscription_model.dart';
import 'package:warsha_app/features/subscription/data/models/subscription_plan_model.dart';
import 'package:warsha_app/features/subscription/data/models/verify_purchase_request_model.dart';

abstract class SubscriptionRemoteDataSource {
  Future<List<SubscriptionPlanModel>> getPlans({String? role});
  Future<MySubscriptionModel> getMySubscription();
  Future<MySubscriptionModel> verifyPurchase(VerifyPurchaseRequestModel request);
  Future<FeatureAccessModel> getFeatures();
}

class SubscriptionRemoteDataSourceImpl implements SubscriptionRemoteDataSource {
  final DioClient _dioClient;

  SubscriptionRemoteDataSourceImpl({required DioClient dioClient})
    : _dioClient = dioClient;

  @override
  Future<List<SubscriptionPlanModel>> getPlans({String? role}) async {
    final response = await _dioClient.dio.get(
      ApiConstants.subscriptionPlans,
      queryParameters: {'role': ?role},
    );
    return (response.data as List)
        .map((e) => SubscriptionPlanModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<MySubscriptionModel> getMySubscription() async {
    final response = await _dioClient.dio.get(ApiConstants.mySubscription);
    return MySubscriptionModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<MySubscriptionModel> verifyPurchase(VerifyPurchaseRequestModel request) async {
    final response = await _dioClient.dio.post(
      ApiConstants.verifyPurchase,
      data: request.toJson(),
    );
    return MySubscriptionModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<FeatureAccessModel> getFeatures() async {
    final response = await _dioClient.dio.get(
      ApiConstants.subscriptionFeatures,
    );
    return FeatureAccessModel.fromJson(response.data as Map<String, dynamic>);
  }
}
