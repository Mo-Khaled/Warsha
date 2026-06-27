import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/models/user_model.dart';
import 'package:warsha_app/features/admin/data/repositories/admin_repository.dart';

abstract class AdminUsersState extends Equatable {
  const AdminUsersState();
  @override
  List<Object?> get props => [];
}

class AdminUsersInitial extends AdminUsersState {}
class AdminUsersLoading extends AdminUsersState {}

class AdminUsersLoaded extends AdminUsersState {
  final List<UserModel> users;
  const AdminUsersLoaded(this.users);
  @override
  List<Object?> get props => [users];
}

class AdminUsersError extends AdminUsersState {
  final String message;
  const AdminUsersError(this.message);
  @override
  List<Object?> get props => [message];
}

class AdminUsersCubit extends Cubit<AdminUsersState> {
  final AdminRepository _adminRepository;

  AdminUsersCubit({required AdminRepository adminRepository})
      : _adminRepository = adminRepository,
        super(AdminUsersInitial());

  Future<void> loadUsers() async {
    emit(AdminUsersLoading());
    final result = await _adminRepository.getUsers();
    result.fold(
      (failure) => emit(AdminUsersError(failure.message)),
      (users) => emit(AdminUsersLoaded(users)),
    );
  }

  Future<void> disableUser(String id) async {
    final result = await _adminRepository.disableUser(id);
    await result.fold(
      (failure) async => emit(AdminUsersError(failure.message)),
      (_) async => await loadUsers(),
    );
  }

  Future<void> enableUser(String id) async {
    final result = await _adminRepository.enableUser(id);
    await result.fold(
      (failure) async => emit(AdminUsersError(failure.message)),
      (_) async => await loadUsers(),
    );
  }
}
