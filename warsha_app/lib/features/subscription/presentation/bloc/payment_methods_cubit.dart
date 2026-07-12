import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/subscription/data/models/add_payment_method_response_model.dart';
import 'package:warsha_app/features/subscription/data/models/payment_method_model.dart';
import 'package:warsha_app/features/subscription/data/repositories/subscription_repository.dart';

abstract class PaymentMethodsState extends Equatable {
  const PaymentMethodsState();
  @override
  List<Object?> get props => [];
}

class PaymentMethodsInitial extends PaymentMethodsState {}

class PaymentMethodsLoading extends PaymentMethodsState {}

class PaymentMethodsLoaded extends PaymentMethodsState {
  final List<PaymentMethodModel> methods;
  const PaymentMethodsLoaded(this.methods);
  @override
  List<Object?> get props => [methods];
}

/// Emitted right after a successful setup() call so the screen can push the
/// add-card WebView — distinct from PaymentMethodsLoaded for the same reason
/// SubscriptionCheckoutReady is distinct from SubscriptionLoaded.
class PaymentMethodSetupReady extends PaymentMethodsState {
  final AddPaymentMethodResponseModel setup;
  const PaymentMethodSetupReady(this.setup);
  @override
  List<Object?> get props => [setup];
}

class PaymentMethodsError extends PaymentMethodsState {
  final String message;
  const PaymentMethodsError(this.message);
  @override
  List<Object?> get props => [message];
}

class PaymentMethodsCubit extends Cubit<PaymentMethodsState> {
  final SubscriptionRepository _subscriptionRepository;

  PaymentMethodsCubit({required SubscriptionRepository subscriptionRepository})
    : _subscriptionRepository = subscriptionRepository,
      super(PaymentMethodsInitial());

  Future<void> loadMethods() async {
    emit(PaymentMethodsLoading());
    final result = await _subscriptionRepository.getPaymentMethods();
    result.fold(
      (failure) => emit(PaymentMethodsError(failure.message)),
      (methods) => emit(PaymentMethodsLoaded(methods)),
    );
  }

  Future<void> deleteMethod(String id) async {
    final result = await _subscriptionRepository.deletePaymentMethod(id);
    await result.fold(
      (failure) async => emit(PaymentMethodsError(failure.message)),
      (_) async => await loadMethods(),
    );
  }

  Future<void> setDefault(String id) async {
    final result = await _subscriptionRepository.setDefaultPaymentMethod(id);
    await result.fold(
      (failure) async => emit(PaymentMethodsError(failure.message)),
      (_) async => await loadMethods(),
    );
  }

  Future<void> setup({String? returnUrl}) async {
    emit(PaymentMethodsLoading());
    final result = await _subscriptionRepository.setupPaymentMethod(
      returnUrl: returnUrl,
    );
    result.fold(
      (failure) => emit(PaymentMethodsError(failure.message)),
      (setup) => emit(PaymentMethodSetupReady(setup)),
    );
  }
}
