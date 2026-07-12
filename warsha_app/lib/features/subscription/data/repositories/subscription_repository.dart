import 'package:dartz/dartz.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/repositories/base_repository.dart';
import 'package:warsha_app/features/subscription/data/datasources/subscription_remote_data_source.dart';
import 'package:warsha_app/features/subscription/data/models/add_payment_method_response_model.dart';
import 'package:warsha_app/features/subscription/data/models/cancel_subscription_request_model.dart';
import 'package:warsha_app/features/subscription/data/models/feature_access_model.dart';
import 'package:warsha_app/features/subscription/data/models/my_subscription_model.dart';
import 'package:warsha_app/features/subscription/data/models/payment_method_model.dart';
import 'package:warsha_app/features/subscription/data/models/payment_transaction_model.dart';
import 'package:warsha_app/features/subscription/data/models/subscribe_request_model.dart';
import 'package:warsha_app/features/subscription/data/models/subscription_checkout_response_model.dart';
import 'package:warsha_app/features/subscription/data/models/subscription_plan_model.dart';

class SubscriptionRepository with BaseRepository {
  final SubscriptionRemoteDataSource _remoteDataSource;

  SubscriptionRepository({
    required SubscriptionRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  Future<Either<Failure, List<SubscriptionPlanModel>>> getPlans({
    String? role,
  }) => call(() => _remoteDataSource.getPlans(role: role));

  Future<Either<Failure, MySubscriptionModel>> getMySubscription() =>
      call(() => _remoteDataSource.getMySubscription());

  Future<Either<Failure, SubscriptionCheckoutResponseModel>> subscribe(
    SubscribeRequestModel request,
  ) => call(() => _remoteDataSource.subscribe(request));

  Future<Either<Failure, void>> cancelSubscription(
    CancelSubscriptionRequestModel request,
  ) => call(() => _remoteDataSource.cancelSubscription(request));

  Future<Either<Failure, List<PaymentTransactionModel>>> getTransactions() =>
      call(() => _remoteDataSource.getTransactions());

  Future<Either<Failure, FeatureAccessModel>> getFeatures() =>
      call(() => _remoteDataSource.getFeatures());

  Future<Either<Failure, List<PaymentMethodModel>>> getPaymentMethods() =>
      call(() => _remoteDataSource.getPaymentMethods());

  Future<Either<Failure, void>> deletePaymentMethod(String id) =>
      call(() => _remoteDataSource.deletePaymentMethod(id));

  Future<Either<Failure, AddPaymentMethodResponseModel>> setupPaymentMethod({
    String? returnUrl,
  }) => call(() => _remoteDataSource.setupPaymentMethod(returnUrl: returnUrl));

  Future<Either<Failure, void>> setDefaultPaymentMethod(String id) =>
      call(() => _remoteDataSource.setDefaultPaymentMethod(id));
}
