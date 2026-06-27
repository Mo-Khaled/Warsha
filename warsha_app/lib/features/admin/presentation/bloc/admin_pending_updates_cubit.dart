import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/admin/data/models/admin_request_models.dart';
import 'package:warsha_app/features/admin/data/repositories/admin_repository.dart';

abstract class AdminPendingUpdatesState extends Equatable {
  const AdminPendingUpdatesState();
  @override
  List<Object?> get props => [];
}

class AdminPendingUpdatesInitial extends AdminPendingUpdatesState {}
class AdminPendingUpdatesLoading extends AdminPendingUpdatesState {}

class AdminPendingUpdatesLoaded extends AdminPendingUpdatesState {
  final List<WorkshopPendingUpdateModel> updates;
  const AdminPendingUpdatesLoaded(this.updates);
  @override
  List<Object?> get props => [updates];
}

class AdminPendingUpdatesError extends AdminPendingUpdatesState {
  final String message;
  const AdminPendingUpdatesError(this.message);
  @override
  List<Object?> get props => [message];
}

class AdminPendingUpdatesCubit extends Cubit<AdminPendingUpdatesState> {
  final AdminRepository _adminRepository;

  AdminPendingUpdatesCubit({required AdminRepository adminRepository})
      : _adminRepository = adminRepository,
        super(AdminPendingUpdatesInitial());

  Future<void> loadUpdates() async {
    emit(AdminPendingUpdatesLoading());
    final result = await _adminRepository.getPendingUpdates();
    result.fold(
      (failure) => emit(AdminPendingUpdatesError(failure.message)),
      (updates) => emit(AdminPendingUpdatesLoaded(updates)),
    );
  }

  Future<void> approveUpdate(String id) async {
    final result = await _adminRepository.approveUpdate(id);
    await result.fold(
      (failure) async => emit(AdminPendingUpdatesError(failure.message)),
      (_) async => await loadUpdates(),
    );
  }

  Future<void> rejectUpdate(String id) async {
    final result = await _adminRepository.rejectUpdate(id);
    await result.fold(
      (failure) async => emit(AdminPendingUpdatesError(failure.message)),
      (_) async => await loadUpdates(),
    );
  }
}
