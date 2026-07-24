import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/state/domain_refresh_notifier.dart';
import 'package:warsha_app/features/vehicle/data/models/vehicle_model.dart';
import 'package:warsha_app/features/vehicle/data/repositories/vehicle_repository.dart';

abstract class VehicleDetailState extends Equatable {
  const VehicleDetailState();
  @override
  List<Object?> get props => [];
}

class VehicleDetailInitial extends VehicleDetailState {}

class VehicleDetailLoading extends VehicleDetailState {}

class VehicleDetailLoaded extends VehicleDetailState {
  final VehicleModel vehicle;
  const VehicleDetailLoaded(this.vehicle);
  @override
  List<Object?> get props => [vehicle];
}

class VehicleDetailError extends VehicleDetailState {
  final String message;
  const VehicleDetailError(this.message);
  @override
  List<Object?> get props => [message];
}

class VehicleDetailCubit extends Cubit<VehicleDetailState> {
  final VehicleRepository _vehicleRepository;
  final DomainRefreshNotifier _refreshNotifier;

  VehicleDetailCubit({
    required VehicleRepository vehicleRepository,
    required DomainRefreshNotifier refreshNotifier,
  }) : _vehicleRepository = vehicleRepository,
       _refreshNotifier = refreshNotifier,
       super(VehicleDetailInitial());

  Future<void> loadVehicle(String id) async {
    emit(VehicleDetailLoading());
    final result = await _vehicleRepository.getVehicle(id);
    result.fold(
      (failure) => emit(VehicleDetailError(failure.message)),
      (vehicle) => emit(VehicleDetailLoaded(vehicle)),
    );
  }

  Future<void> updateMileage(String id, int mileage) async {
    final result = await _vehicleRepository.updateMileage(id, mileage);
    await result.fold(
      (failure) async => emit(VehicleDetailError(failure.message)),
      (_) async => await loadVehicle(id),
    );
  }

  /// Deletes the vehicle without touching [state] â€” the caller keeps the
  /// currently loaded vehicle on screen and manages its own "deleting" UI
  /// state, since this is a one-off destructive action, not a data refresh.
  /// Returns null on success, or an error message on failure.
  Future<String?> deleteVehicle(String id) async {
    final result = await _vehicleRepository.deleteVehicle(id);
    return result.fold((failure) => failure.message, (_) {
      _refreshNotifier.notify(RefreshDomain.vehicles);
      return null;
    });
  }
}
