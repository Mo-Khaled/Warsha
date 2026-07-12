import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/subscription/data/models/cancel_subscription_request_model.dart';
import 'package:warsha_app/features/subscription/data/models/feature_access_model.dart';
import 'package:warsha_app/features/subscription/data/models/my_subscription_model.dart';
import 'package:warsha_app/features/subscription/data/models/subscribe_request_model.dart';
import 'package:warsha_app/features/subscription/data/models/subscription_checkout_response_model.dart';
import 'package:warsha_app/features/subscription/data/models/subscription_plan_model.dart';
import 'package:warsha_app/features/subscription/data/repositories/subscription_repository.dart';

abstract class SubscriptionState extends Equatable {
  const SubscriptionState();
  @override
  List<Object?> get props => [];
}

class SubscriptionInitial extends SubscriptionState {}

class SubscriptionLoading extends SubscriptionState {}

class SubscriptionLoaded extends SubscriptionState {
  final List<SubscriptionPlanModel> plans;
  final MySubscriptionModel mySubscription;
  final FeatureAccessModel features;

  const SubscriptionLoaded({
    required this.plans,
    required this.mySubscription,
    required this.features,
  });

  @override
  List<Object?> get props => [plans, mySubscription, features];
}

/// Emitted right after a successful subscribe() call so the screen can push
/// the checkout WebView — distinct from SubscriptionLoaded so the UI doesn't
/// need to guess intent from a loaded-state side effect.
class SubscriptionCheckoutReady extends SubscriptionState {
  final SubscriptionCheckoutResponseModel checkout;
  const SubscriptionCheckoutReady(this.checkout);
  @override
  List<Object?> get props => [checkout];
}

class SubscriptionError extends SubscriptionState {
  final String message;
  const SubscriptionError(this.message);
  @override
  List<Object?> get props => [message];
}

class SubscriptionCubit extends Cubit<SubscriptionState> {
  final SubscriptionRepository _subscriptionRepository;
  String? _role;

  SubscriptionCubit({required SubscriptionRepository subscriptionRepository})
    : _subscriptionRepository = subscriptionRepository,
      super(SubscriptionInitial());

  Future<void> loadAll(String role) async {
    _role = role;
    emit(SubscriptionLoading());

    // Kick off all three requests before awaiting any of them so they run
    // concurrently, without needing a heterogeneous Future.wait list.
    final plansFuture = _subscriptionRepository.getPlans(role: role);
    final mySubscriptionFuture = _subscriptionRepository.getMySubscription();
    final featuresFuture = _subscriptionRepository.getFeatures();

    final plansResult = await plansFuture;
    final mySubscriptionResult = await mySubscriptionFuture;
    final featuresResult = await featuresFuture;

    if (plansResult.isLeft() ||
        mySubscriptionResult.isLeft() ||
        featuresResult.isLeft()) {
      final message =
          plansResult.fold((f) => f.message, (_) => null) ??
          mySubscriptionResult.fold((f) => f.message, (_) => null) ??
          featuresResult.fold((f) => f.message, (_) => null) ??
          'Failed to load subscription details.';
      emit(SubscriptionError(message));
      return;
    }

    emit(
      SubscriptionLoaded(
        plans: plansResult.getOrElse(() => const []),
        mySubscription: mySubscriptionResult.getOrElse(
          () => const MySubscriptionModel(tier: 'FREE'),
        ),
        features: featuresResult.getOrElse(
          () => const FeatureAccessModel(
            tier: 'FREE',
            canUseAiChat: false,
            remainingAiMessages: 0,
            canUploadPhotos: false,
            hasPriorityListing: false,
            hasAdvancedAnalytics: false,
            canAddVehicle: false,
            maxVehicles: 0,
            canAcceptBooking: false,
            maxActiveBookings: 0,
            canExportData: false,
            hasFeaturedBadge: false,
          ),
        ),
      ),
    );
  }

  Future<void> subscribe(SubscribeRequestModel request) async {
    emit(SubscriptionLoading());
    final result = await _subscriptionRepository.subscribe(request);
    result.fold(
      (failure) => emit(SubscriptionError(failure.message)),
      (checkout) => emit(SubscriptionCheckoutReady(checkout)),
    );
  }

  Future<void> cancel(CancelSubscriptionRequestModel request) async {
    emit(SubscriptionLoading());
    final result = await _subscriptionRepository.cancelSubscription(request);
    await result.fold(
      (failure) async => emit(SubscriptionError(failure.message)),
      (_) async {
        if (_role != null) await loadAll(_role!);
      },
    );
  }

  Future<void> refresh() async {
    if (_role != null) await loadAll(_role!);
  }
}
