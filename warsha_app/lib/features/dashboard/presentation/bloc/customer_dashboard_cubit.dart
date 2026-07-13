import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/dashboard/data/models/dashboard_model.dart';
import 'package:warsha_app/features/dashboard/data/repositories/dashboard_repository.dart';

abstract class CustomerDashboardState extends Equatable {
  const CustomerDashboardState();
  @override
  List<Object?> get props => [];
}

class CustomerDashboardInitial extends CustomerDashboardState {}
class CustomerDashboardLoading extends CustomerDashboardState {}

class CustomerDashboardLoaded extends CustomerDashboardState {
  final CustomerDashboardModel stats;
  const CustomerDashboardLoaded(this.stats);
  @override
  List<Object?> get props => [stats];
}

class CustomerDashboardError extends CustomerDashboardState {
  final String message;
  const CustomerDashboardError(this.message);
  @override
  List<Object?> get props => [message];
}

class CustomerDashboardCubit extends Cubit<CustomerDashboardState> {
  final DashboardRepository _dashboardRepository;

  CustomerDashboardCubit({required DashboardRepository dashboardRepository})
      : _dashboardRepository = dashboardRepository,
        super(CustomerDashboardInitial());

  Future<void> loadDashboard() async {
    // Skip the loading flash on a refresh-in-place (e.g. after cancelling a
    // booking) — only show the full skeleton on the very first load.
    if (state is! CustomerDashboardLoaded) emit(CustomerDashboardLoading());
    final result = await _dashboardRepository.getCustomerDashboard();
    result.fold(
      (failure) => emit(CustomerDashboardError(failure.message)),
      (stats) => emit(CustomerDashboardLoaded(stats)),
    );
  }
}
