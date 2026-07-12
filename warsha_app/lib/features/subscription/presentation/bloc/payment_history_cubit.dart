import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/subscription/data/models/payment_transaction_model.dart';
import 'package:warsha_app/features/subscription/data/repositories/subscription_repository.dart';

abstract class PaymentHistoryState extends Equatable {
  const PaymentHistoryState();
  @override
  List<Object?> get props => [];
}

class PaymentHistoryInitial extends PaymentHistoryState {}

class PaymentHistoryLoading extends PaymentHistoryState {}

class PaymentHistoryLoaded extends PaymentHistoryState {
  final List<PaymentTransactionModel> transactions;
  const PaymentHistoryLoaded(this.transactions);
  @override
  List<Object?> get props => [transactions];
}

class PaymentHistoryError extends PaymentHistoryState {
  final String message;
  const PaymentHistoryError(this.message);
  @override
  List<Object?> get props => [message];
}

class PaymentHistoryCubit extends Cubit<PaymentHistoryState> {
  final SubscriptionRepository _subscriptionRepository;

  PaymentHistoryCubit({required SubscriptionRepository subscriptionRepository})
    : _subscriptionRepository = subscriptionRepository,
      super(PaymentHistoryInitial());

  Future<void> loadTransactions() async {
    emit(PaymentHistoryLoading());
    final result = await _subscriptionRepository.getTransactions();
    result.fold(
      (failure) => emit(PaymentHistoryError(failure.message)),
      (transactions) => emit(PaymentHistoryLoaded(transactions)),
    );
  }
}
