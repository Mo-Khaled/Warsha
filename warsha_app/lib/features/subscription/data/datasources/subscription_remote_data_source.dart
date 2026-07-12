import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/features/subscription/data/models/add_payment_method_response_model.dart';
import 'package:warsha_app/features/subscription/data/models/cancel_subscription_request_model.dart';
import 'package:warsha_app/features/subscription/data/models/feature_access_model.dart';
import 'package:warsha_app/features/subscription/data/models/my_subscription_model.dart';
import 'package:warsha_app/features/subscription/data/models/payment_method_model.dart';
import 'package:warsha_app/features/subscription/data/models/payment_transaction_model.dart';
import 'package:warsha_app/features/subscription/data/models/subscribe_request_model.dart';
import 'package:warsha_app/features/subscription/data/models/subscription_checkout_response_model.dart';
import 'package:warsha_app/features/subscription/data/models/subscription_plan_model.dart';

abstract class SubscriptionRemoteDataSource {
  Future<List<SubscriptionPlanModel>> getPlans({String? role});
  Future<MySubscriptionModel> getMySubscription();
  Future<SubscriptionCheckoutResponseModel> subscribe(
    SubscribeRequestModel request,
  );
  Future<void> cancelSubscription(CancelSubscriptionRequestModel request);
  Future<List<PaymentTransactionModel>> getTransactions();
  Future<FeatureAccessModel> getFeatures();
  Future<List<PaymentMethodModel>> getPaymentMethods();
  Future<void> deletePaymentMethod(String id);
  Future<AddPaymentMethodResponseModel> setupPaymentMethod({String? returnUrl});
  Future<void> setDefaultPaymentMethod(String id);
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
  Future<SubscriptionCheckoutResponseModel> subscribe(
    SubscribeRequestModel request,
  ) async {
    final response = await _dioClient.dio.post(
      ApiConstants.subscribe,
      data: request.toJson(),
    );
    return SubscriptionCheckoutResponseModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<void> cancelSubscription(
    CancelSubscriptionRequestModel request,
  ) async {
    await _dioClient.dio.post(
      ApiConstants.cancelSubscription,
      data: request.toJson(),
    );
  }

  @override
  Future<List<PaymentTransactionModel>> getTransactions() async {
    final response = await _dioClient.dio.get(
      ApiConstants.subscriptionTransactions,
    );
    return (response.data as List)
        .map((e) => PaymentTransactionModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<FeatureAccessModel> getFeatures() async {
    final response = await _dioClient.dio.get(
      ApiConstants.subscriptionFeatures,
    );
    return FeatureAccessModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<PaymentMethodModel>> getPaymentMethods() async {
    final response = await _dioClient.dio.get(ApiConstants.paymentMethods);
    return (response.data as List)
        .map((e) => PaymentMethodModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> deletePaymentMethod(String id) async {
    await _dioClient.dio.delete(ApiConstants.paymentMethod(id));
  }

  @override
  Future<AddPaymentMethodResponseModel> setupPaymentMethod({
    String? returnUrl,
  }) async {
    final response = await _dioClient.dio.post(
      ApiConstants.paymentMethodSetup,
      data: {'returnUrl': ?returnUrl},
    );
    return AddPaymentMethodResponseModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }

  @override
  Future<void> setDefaultPaymentMethod(String id) async {
    await _dioClient.dio.put(ApiConstants.paymentMethodSetDefault(id));
  }
}
