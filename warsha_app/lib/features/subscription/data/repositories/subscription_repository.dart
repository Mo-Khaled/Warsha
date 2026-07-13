import 'package:dartz/dartz.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/repositories/base_repository.dart';
import 'package:warsha_app/features/subscription/data/datasources/subscription_remote_data_source.dart';
import 'package:warsha_app/features/subscription/data/models/feature_access_model.dart';
import 'package:warsha_app/features/subscription/data/models/my_subscription_model.dart';
import 'package:warsha_app/features/subscription/data/models/subscription_plan_model.dart';
import 'package:warsha_app/features/subscription/data/models/verify_purchase_request_model.dart';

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

  Future<Either<Failure, MySubscriptionModel>> verifyPurchase(
    VerifyPurchaseRequestModel request,
  ) => call(() => _remoteDataSource.verifyPurchase(request));

  Future<Either<Failure, FeatureAccessModel>> getFeatures() =>
      call(() => _remoteDataSource.getFeatures());
}
