import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/vehicle/data/models/create_vehicle_request_model.dart';
import 'package:warsha_app/features/vehicle/data/models/update_vehicle_request_model.dart';
import 'package:warsha_app/features/vehicle/data/models/vehicle_model.dart';
import 'package:warsha_app/features/vehicle/data/repositories/vehicle_repository.dart';

abstract class VehicleFormState extends Equatable {
  const VehicleFormState();
  @override
  List<Object?> get props => [];
}

class VehicleFormInitial extends VehicleFormState {}

class VehicleFormSubmitting extends VehicleFormState {}

class VehicleFormSuccess extends VehicleFormState {
  final VehicleModel vehicle;
  const VehicleFormSuccess(this.vehicle);
  @override
  List<Object?> get props => [vehicle];
}

class VehicleFormError extends VehicleFormState {
  final String message;
  const VehicleFormError(this.message);
  @override
  List<Object?> get props => [message];
}

class VehicleFormCubit extends Cubit<VehicleFormState> {
  final VehicleRepository _vehicleRepository;

  VehicleFormCubit({required VehicleRepository vehicleRepository})
      : _vehicleRepository = vehicleRepository,
        super(VehicleFormInitial());

  Future<void> createVehicle(CreateVehicleRequestModel request) async {
    emit(VehicleFormSubmitting());
    final result = await _vehicleRepository.createVehicle(request);
    result.fold(
      (failure) => emit(VehicleFormError(failure.message)),
      (vehicle) => emit(VehicleFormSuccess(vehicle)),
    );
  }

  Future<void> updateVehicle(
    String id,
    UpdateVehicleRequestModel request,
  ) async {
    emit(VehicleFormSubmitting());
    final result = await _vehicleRepository.updateVehicle(id, request);
    result.fold(
      (failure) => emit(VehicleFormError(failure.message)),
      (vehicle) => emit(VehicleFormSuccess(vehicle)),
    );
  }
}
