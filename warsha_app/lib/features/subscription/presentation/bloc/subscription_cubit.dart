import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:warsha_app/features/subscription/data/models/feature_access_model.dart';
import 'package:warsha_app/features/subscription/data/models/my_subscription_model.dart';
import 'package:warsha_app/features/subscription/data/models/subscription_plan_model.dart';
import 'package:warsha_app/features/subscription/data/models/verify_purchase_request_model.dart';
import 'package:warsha_app/features/subscription/data/repositories/subscription_repository.dart';
import 'package:warsha_app/features/subscription/data/services/iap_service.dart';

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

  /// Live, store-localized product details keyed by product id â€” the price
  /// actually charged; the plan model's stored EGP/USD prices are a fallback
  /// display value only, used when a product hasn't loaded yet.
  final Map<String, ProductDetails> storeProducts;

  /// True while a purchase is in flight (from tapping "Choose Plan" until the
  /// backend verification + reload completes) â€” kept separate from
  /// [SubscriptionLoading] so the plan list stays visible during purchase.
  final bool isPurchasing;

  const SubscriptionLoaded({
    required this.plans,
    required this.mySubscription,
    required this.features,
    this.storeProducts = const {},
    this.isPurchasing = false,
  });

  SubscriptionLoaded copyWith({
    Map<String, ProductDetails>? storeProducts,
    bool? isPurchasing,
  }) {
    return SubscriptionLoaded(
      plans: plans,
      mySubscription: mySubscription,
      features: features,
      storeProducts: storeProducts ?? this.storeProducts,
      isPurchasing: isPurchasing ?? this.isPurchasing,
    );
  }

  @override
  List<Object?> get props => [plans, mySubscription, features, storeProducts, isPurchasing];
}

class SubscriptionError extends SubscriptionState {
  final String message;
  const SubscriptionError(this.message);
  @override
  List<Object?> get props => [message];
}

class SubscriptionCubit extends Cubit<SubscriptionState> {
  final SubscriptionRepository _subscriptionRepository;
  final IapService _iapService;
  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;
  String? _role;

  SubscriptionCubit({
    required SubscriptionRepository subscriptionRepository,
    required IapService iapService,
  }) : _subscriptionRepository = subscriptionRepository,
       _iapService = iapService,
       super(SubscriptionInitial()) {
    _purchaseSubscription = _iapService.purchaseStream.listen(_onPurchaseUpdate);
  }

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

    final plans = plansResult.getOrElse(() => const []);
    final storeProducts = await _queryStoreProducts(plans);

    emit(
      SubscriptionLoaded(
        plans: plans,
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
        storeProducts: storeProducts,
      ),
    );
  }

  Future<Map<String, ProductDetails>> _queryStoreProducts(List<SubscriptionPlanModel> plans) async {
    final productIds = <String>{};
    for (final plan in plans) {
      if (plan.isFree) continue;
      final monthly = plan.productId(isApple: _iapService.isApple, isMonthly: true);
      final yearly = plan.productId(isApple: _iapService.isApple, isMonthly: false);
      if (monthly != null) productIds.add(monthly);
      if (yearly != null) productIds.add(yearly);
    }
    if (productIds.isEmpty) return const {};

    if (!await _iapService.isAvailable()) return const {};
    final response = await _iapService.queryProducts(productIds);
    return {for (final product in response.productDetails) product.id: product};
  }

  /// Starts a native purchase for [plan]'s monthly/yearly product. The actual
  /// entitlement update happens asynchronously via the purchase stream once
  /// the store confirms and the backend verifies it.
  Future<void> buy(SubscriptionPlanModel plan, {required bool isMonthly}) async {
    final state = this.state;
    if (state is! SubscriptionLoaded) return;

    final productId = plan.productId(isApple: _iapService.isApple, isMonthly: isMonthly);
    final product = productId != null ? state.storeProducts[productId] : null;
    if (product == null) {
      emit(const SubscriptionError('This plan is not available for purchase yet.'));
      return;
    }

    emit(state.copyWith(isPurchasing: true));
    await _iapService.buy(product);
  }

  Future<void> restorePurchases() async {
    final state = this.state;
    if (state is SubscriptionLoaded) emit(state.copyWith(isPurchasing: true));
    await _iapService.restorePurchases();
  }

  Future<void> refresh() async {
    if (_role != null) await loadAll(_role!);
  }

  Future<void> _onPurchaseUpdate(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          break;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          await _verifyAndComplete(purchase);
          break;
        case PurchaseStatus.error:
          await _iapService.completePurchase(purchase);
          emit(SubscriptionError(purchase.error?.message ?? 'Purchase failed.'));
          break;
        case PurchaseStatus.canceled:
          if (state is SubscriptionLoaded) {
            emit((state as SubscriptionLoaded).copyWith(isPurchasing: false));
          }
          break;
      }
    }
  }

  Future<void> _verifyAndComplete(PurchaseDetails purchase) async {
    final result = await _subscriptionRepository.verifyPurchase(
      VerifyPurchaseRequestModel(
        platform: _iapService.isApple ? 'APPLE' : 'GOOGLE',
        purchaseToken: purchase.verificationData.serverVerificationData,
      ),
    );
    await _iapService.completePurchase(purchase);

    await result.fold(
      (failure) async => emit(SubscriptionError(failure.message)),
      (_) async {
        if (_role != null) await loadAll(_role!);
      },
    );
  }

  @override
  Future<void> close() {
    _purchaseSubscription?.cancel();
    return super.close();
  }
}
