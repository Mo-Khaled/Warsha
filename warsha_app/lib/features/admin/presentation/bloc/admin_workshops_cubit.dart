import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/admin/data/repositories/admin_repository.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';

abstract class AdminWorkshopsState extends Equatable {
  const AdminWorkshopsState();
  @override
  List<Object?> get props => [];
}

class AdminWorkshopsInitial extends AdminWorkshopsState {}
class AdminWorkshopsLoading extends AdminWorkshopsState {}

class AdminWorkshopsLoaded extends AdminWorkshopsState {
  final List<WorkshopModel> workshops;
  const AdminWorkshopsLoaded(this.workshops);
  @override
  List<Object?> get props => [workshops];
}

class AdminWorkshopsError extends AdminWorkshopsState {
  final String message;
  const AdminWorkshopsError(this.message);
  @override
  List<Object?> get props => [message];
}

class AdminWorkshopsCubit extends Cubit<AdminWorkshopsState> {
  final AdminRepository _adminRepository;

  AdminWorkshopsCubit({required AdminRepository adminRepository})
      : _adminRepository = adminRepository,
        super(AdminWorkshopsInitial());

  Future<void> loadWorkshops() async {
    emit(AdminWorkshopsLoading());
    final result = await _adminRepository.getWorkshops();
    result.fold(
      (failure) => emit(AdminWorkshopsError(failure.message)),
      (workshops) => emit(AdminWorkshopsLoaded(workshops)),
    );
  }

  Future<void> suspendWorkshop(String id) async {
    final result = await _adminRepository.suspendWorkshop(id);
    await result.fold(
      (failure) async => emit(AdminWorkshopsError(failure.message)),
      (_) async => await loadWorkshops(),
    );
  }

  Future<void> restoreWorkshop(String id) async {
    final result = await _adminRepository.restoreWorkshop(id);
    await result.fold(
      (failure) async => emit(AdminWorkshopsError(failure.message)),
      (_) async => await loadWorkshops(),
    );
  }
}
