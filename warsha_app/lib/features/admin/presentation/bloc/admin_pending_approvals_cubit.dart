import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/admin/data/repositories/admin_repository.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';

abstract class AdminPendingApprovalsState extends Equatable {
  const AdminPendingApprovalsState();
  @override
  List<Object?> get props => [];
}

class AdminPendingApprovalsInitial extends AdminPendingApprovalsState {}
class AdminPendingApprovalsLoading extends AdminPendingApprovalsState {}

class AdminPendingApprovalsLoaded extends AdminPendingApprovalsState {
  final List<WorkshopModel> workshops;
  const AdminPendingApprovalsLoaded(this.workshops);
  @override
  List<Object?> get props => [workshops];
}

class AdminPendingApprovalsError extends AdminPendingApprovalsState {
  final String message;
  const AdminPendingApprovalsError(this.message);
  @override
  List<Object?> get props => [message];
}

class AdminPendingApprovalsCubit extends Cubit<AdminPendingApprovalsState> {
  final AdminRepository _adminRepository;

  AdminPendingApprovalsCubit({required AdminRepository adminRepository})
      : _adminRepository = adminRepository,
        super(AdminPendingApprovalsInitial());

  Future<void> loadPending() async {
    emit(AdminPendingApprovalsLoading());
    final result = await _adminRepository.getPendingWorkshops();
    result.fold(
      (failure) => emit(AdminPendingApprovalsError(failure.message)),
      (workshops) => emit(AdminPendingApprovalsLoaded(workshops)),
    );
  }

  Future<void> approve(String id) async {
    final result = await _adminRepository.approveWorkshop(id);
    await result.fold(
      (failure) async => emit(AdminPendingApprovalsError(failure.message)),
      (_) async => await loadPending(),
    );
  }

  Future<void> reject(String id, String notes) async {
    final result = await _adminRepository.rejectWorkshop(id, notes);
    await result.fold(
      (failure) async => emit(AdminPendingApprovalsError(failure.message)),
      (_) async => await loadPending(),
    );
  }
}
