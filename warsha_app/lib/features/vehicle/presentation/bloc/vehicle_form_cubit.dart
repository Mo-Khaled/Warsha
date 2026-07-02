import 'dart:io';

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

  Future<void> createVehicle(
    CreateVehicleRequestModel request, {
    File? imageFile,
  }) async {
    emit(VehicleFormSubmitting());
    final result = await _vehicleRepository.createVehicle(request);
    await result.fold(
      (failure) async => emit(VehicleFormError(failure.message)),
      (vehicle) async => _uploadPhotoOrComplete(vehicle, imageFile),
    );
  }

  Future<void> updateVehicle(
    String id,
    UpdateVehicleRequestModel request, {
    File? imageFile,
  }) async {
    emit(VehicleFormSubmitting());
    final result = await _vehicleRepository.updateVehicle(id, request);
    await result.fold(
      (failure) async => emit(VehicleFormError(failure.message)),
      (vehicle) async => _uploadPhotoOrComplete(vehicle, imageFile),
    );
  }

  Future<void> _uploadPhotoOrComplete(
    VehicleModel vehicle,
    File? imageFile,
  ) async {
    if (imageFile == null) {
      emit(VehicleFormSuccess(vehicle));
      return;
    }

    final uploadResult = await _vehicleRepository.uploadPhoto(
      vehicle.id,
      imageFile,
    );
    uploadResult.fold(
      (failure) => emit(VehicleFormError(failure.message)),
      (updatedVehicle) => emit(VehicleFormSuccess(updatedVehicle)),
    );
  }
}
