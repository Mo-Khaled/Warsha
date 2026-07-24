import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/state/domain_refresh_notifier.dart';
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
  final String? warningMessage;
  const VehicleFormSuccess(this.vehicle, {this.warningMessage});
  @override
  List<Object?> get props => [vehicle, warningMessage];
}

class VehicleFormError extends VehicleFormState {
  final String message;
  const VehicleFormError(this.message);
  @override
  List<Object?> get props => [message];
}

class VehicleFormCubit extends Cubit<VehicleFormState> {
  final VehicleRepository _vehicleRepository;
  final DomainRefreshNotifier _refreshNotifier;

  VehicleFormCubit({
    required VehicleRepository vehicleRepository,
    required DomainRefreshNotifier refreshNotifier,
  }) : _vehicleRepository = vehicleRepository,
       _refreshNotifier = refreshNotifier,
       super(VehicleFormInitial());

  Future<void> createVehicle(
    CreateVehicleRequestModel request, {
    File? imageFile,
  }) async {
    emit(VehicleFormSubmitting());
    final result = await _vehicleRepository.createVehicle(request);
    await result.fold(
      (failure) async => emit(VehicleFormError(failure.message)),
      (vehicle) => _finishPhotoUpdate(vehicle, imageFile: imageFile),
    );
  }

  Future<void> updateVehicle(
    String id,
    UpdateVehicleRequestModel request, {
    File? imageFile,
    bool removePhoto = false,
  }) async {
    emit(VehicleFormSubmitting());
    final result = await _vehicleRepository.updateVehicle(id, request);
    await result.fold(
      (failure) async => emit(VehicleFormError(failure.message)),
      (vehicle) => _finishPhotoUpdate(
        vehicle,
        imageFile: imageFile,
        removePhoto: removePhoto,
      ),
    );
  }

  Future<void> retryPhoto(VehicleModel vehicle, File imageFile) async {
    emit(VehicleFormSubmitting());
    await _finishPhotoUpdate(vehicle, imageFile: imageFile);
  }

  Future<void> _finishPhotoUpdate(
    VehicleModel vehicle, {
    File? imageFile,
    bool removePhoto = false,
  }) async {
    if (imageFile == null && !removePhoto) {
      _refreshNotifier.notify(RefreshDomain.vehicles);
      emit(VehicleFormSuccess(vehicle));
      return;
    }

    final photoResult = imageFile != null
        ? await _vehicleRepository.uploadPhoto(vehicle.id, imageFile)
        : await _vehicleRepository.deletePhoto(vehicle.id);
    photoResult.fold(
      (failure) {
        _refreshNotifier.notify(RefreshDomain.vehicles);
        emit(VehicleFormSuccess(vehicle, warningMessage: failure.message));
      },
      (updatedVehicle) {
        _refreshNotifier.notify(RefreshDomain.vehicles);
        emit(VehicleFormSuccess(updatedVehicle));
      },
    );
  }
}
