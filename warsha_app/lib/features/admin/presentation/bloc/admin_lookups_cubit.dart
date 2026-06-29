import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/features/admin/data/models/admin_request_models.dart';
import 'package:warsha_app/features/admin/data/repositories/admin_repository.dart';
import 'package:warsha_app/features/lookup/data/repositories/lookup_repository_impl.dart';

abstract class AdminLookupsState extends Equatable {
  const AdminLookupsState();
  @override
  List<Object?> get props => [];
}

class AdminLookupsInitial extends AdminLookupsState {}
class AdminLookupsLoading extends AdminLookupsState {}

class AdminLookupsLoaded extends AdminLookupsState {
  final List<LookupModel> items;
  const AdminLookupsLoaded(this.items);
  @override
  List<Object?> get props => [items];
}

class AdminLookupsError extends AdminLookupsState {
  final String message;
  const AdminLookupsError(this.message);
  @override
  List<Object?> get props => [message];
}

class AdminLookupsCubit extends Cubit<AdminLookupsState> {
  final AdminRepository _adminRepository;
  final LookupRepository _lookupRepository;

  AdminLookupsCubit({
    required AdminRepository adminRepository,
    required LookupRepository lookupRepository,
  })  : _adminRepository = adminRepository,
        _lookupRepository = lookupRepository,
        super(AdminLookupsInitial());

  Future<void> loadBrands() async {
    emit(AdminLookupsLoading());
    final result = await _lookupRepository.getBrands();
    result.fold(
      (failure) => emit(AdminLookupsError(failure.message)),
      (brands) => emit(AdminLookupsLoaded(brands)),
    );
  }

  Future<void> loadColors() async {
    emit(AdminLookupsLoading());
    final result = await _lookupRepository.getColors();
    result.fold(
      (failure) => emit(AdminLookupsError(failure.message)),
      (colors) => emit(AdminLookupsLoaded(colors)),
    );
  }

  Future<void> loadServices() async {
    emit(AdminLookupsLoading());
    final result = await _lookupRepository.getServices();
    result.fold(
      (failure) => emit(AdminLookupsError(failure.message)),
      (services) => emit(AdminLookupsLoaded(services.cast<LookupModel>())),
    );
  }

  Future<void> createBrand(String name) async {
    final result = await _adminRepository
        .createBrand(AdminLookupRequestModel(name: name));
    await result.fold(
      (failure) async => emit(AdminLookupsError(failure.message)),
      (_) async => await loadBrands(),
    );
  }

  Future<void> deleteBrand(String id) async {
    final result = await _adminRepository.deleteBrand(id);
    await result.fold(
      (failure) async => emit(AdminLookupsError(failure.message)),
      (_) async => await loadBrands(),
    );
  }

  Future<void> createColor(String name) async {
    final result = await _adminRepository
        .createColor(AdminLookupRequestModel(name: name));
    await result.fold(
      (failure) async => emit(AdminLookupsError(failure.message)),
      (_) async => await loadColors(),
    );
  }

  Future<void> deleteColor(String id) async {
    final result = await _adminRepository.deleteColor(id);
    await result.fold(
      (failure) async => emit(AdminLookupsError(failure.message)),
      (_) async => await loadColors(),
    );
  }

  Future<void> deleteService(String id) async {
    final result = await _adminRepository.deleteService(id);
    await result.fold(
      (failure) async => emit(AdminLookupsError(failure.message)),
      (_) async => await loadServices(),
    );
  }

  Future<void> updateBrand(String id, String name) async {
    final result = await _adminRepository.updateBrand(id, AdminLookupRequestModel(name: name));
    await result.fold(
      (failure) async => emit(AdminLookupsError(failure.message)),
      (_) async => await loadBrands(),
    );
  }

  Future<void> updateColor(String id, String name) async {
    final result = await _adminRepository.updateColor(id, AdminLookupRequestModel(name: name));
    await result.fold(
      (failure) async => emit(AdminLookupsError(failure.message)),
      (_) async => await loadColors(),
    );
  }

  Future<void> createFuelType(String name) async {
    final result = await _adminRepository.createFuelType(AdminLookupRequestModel(name: name));
    await result.fold(
      (failure) async => emit(AdminLookupsError(failure.message)),
      (_) async => await _reloadFuelTypes(),
    );
  }

  Future<void> updateFuelType(String id, String name) async {
    final result = await _adminRepository.updateFuelType(id, AdminLookupRequestModel(name: name));
    await result.fold(
      (failure) async => emit(AdminLookupsError(failure.message)),
      (_) async => await _reloadFuelTypes(),
    );
  }

  Future<void> deleteFuelType(String id) async {
    final result = await _adminRepository.deleteFuelType(id);
    await result.fold(
      (failure) async => emit(AdminLookupsError(failure.message)),
      (_) async => await _reloadFuelTypes(),
    );
  }

  Future<void> createTransmissionType(String name) async {
    final result = await _adminRepository.createTransmissionType(AdminLookupRequestModel(name: name));
    await result.fold(
      (failure) async => emit(AdminLookupsError(failure.message)),
      (_) async => await _reloadTransmissionTypes(),
    );
  }

  Future<void> updateTransmissionType(String id, String name) async {
    final result = await _adminRepository.updateTransmissionType(id, AdminLookupRequestModel(name: name));
    await result.fold(
      (failure) async => emit(AdminLookupsError(failure.message)),
      (_) async => await _reloadTransmissionTypes(),
    );
  }

  Future<void> deleteTransmissionType(String id) async {
    final result = await _adminRepository.deleteTransmissionType(id);
    await result.fold(
      (failure) async => emit(AdminLookupsError(failure.message)),
      (_) async => await _reloadTransmissionTypes(),
    );
  }

  Future<void> createReminderType(String name) async {
    final result = await _adminRepository.createReminderType(AdminLookupRequestModel(name: name));
    await result.fold(
      (failure) async => emit(AdminLookupsError(failure.message)),
      (_) async => await _reloadReminderTypes(),
    );
  }

  Future<void> updateReminderType(String id, String name) async {
    final result = await _adminRepository.updateReminderType(id, AdminLookupRequestModel(name: name));
    await result.fold(
      (failure) async => emit(AdminLookupsError(failure.message)),
      (_) async => await _reloadReminderTypes(),
    );
  }

  Future<void> deleteReminderType(String id) async {
    final result = await _adminRepository.deleteReminderType(id);
    await result.fold(
      (failure) async => emit(AdminLookupsError(failure.message)),
      (_) async => await _reloadReminderTypes(),
    );
  }

  Future<void> _reloadFuelTypes() async {
    final result = await _lookupRepository.getFuelTypes();
    result.fold(
      (failure) => emit(AdminLookupsError(failure.message)),
      (items) => emit(AdminLookupsLoaded(items)),
    );
  }

  Future<void> _reloadTransmissionTypes() async {
    final result = await _lookupRepository.getTransmissionTypes();
    result.fold(
      (failure) => emit(AdminLookupsError(failure.message)),
      (items) => emit(AdminLookupsLoaded(items)),
    );
  }

  Future<void> _reloadReminderTypes() async {
    final result = await _lookupRepository.getReminderTypes();
    result.fold(
      (failure) => emit(AdminLookupsError(failure.message)),
      (items) => emit(AdminLookupsLoaded(items)),
    );
  }
}
