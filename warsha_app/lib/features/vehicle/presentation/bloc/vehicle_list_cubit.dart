import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/vehicle/data/models/vehicle_model.dart';
import 'package:warsha_app/features/vehicle/data/repositories/vehicle_repository.dart';

abstract class VehicleListState extends Equatable {
  const VehicleListState();
  @override
  List<Object?> get props => [];
}

class VehicleListInitial extends VehicleListState {}

class VehicleListLoading extends VehicleListState {}

class VehicleListLoaded extends VehicleListState {
  final List<VehicleModel> vehicles;
  const VehicleListLoaded(this.vehicles);
  @override
  List<Object?> get props => [vehicles];
}

class VehicleListError extends VehicleListState {
  final String message;
  const VehicleListError(this.message);
  @override
  List<Object?> get props => [message];
}

class VehicleListCubit extends Cubit<VehicleListState> {
  final VehicleRepository _vehicleRepository;

  VehicleListCubit({required VehicleRepository vehicleRepository})
      : _vehicleRepository = vehicleRepository,
        super(VehicleListInitial());

  Future<void> loadVehicles() async {
    emit(VehicleListLoading());
    final result = await _vehicleRepository.getVehicles();
    result.fold(
      (failure) => emit(VehicleListError(failure.message)),
      (vehicles) => emit(VehicleListLoaded(vehicles)),
    );
  }

  Future<void> deleteVehicle(String id) async {
    final result = await _vehicleRepository.deleteVehicle(id);
    await result.fold(
      (failure) async => emit(VehicleListError(failure.message)),
      (_) async => await loadVehicles(),
    );
  }
}
