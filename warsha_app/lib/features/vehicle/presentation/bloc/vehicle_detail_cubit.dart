import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

  VehicleDetailCubit({required VehicleRepository vehicleRepository})
      : _vehicleRepository = vehicleRepository,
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
}
