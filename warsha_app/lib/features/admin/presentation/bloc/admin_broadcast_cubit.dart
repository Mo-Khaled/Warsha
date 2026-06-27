import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/admin/data/models/admin_request_models.dart';
import 'package:warsha_app/features/admin/data/repositories/admin_repository.dart';

abstract class AdminBroadcastState extends Equatable {
  const AdminBroadcastState();
  @override
  List<Object?> get props => [];
}

class AdminBroadcastInitial extends AdminBroadcastState {}
class AdminBroadcastSubmitting extends AdminBroadcastState {}
class AdminBroadcastSuccess extends AdminBroadcastState {}

class AdminBroadcastError extends AdminBroadcastState {
  final String message;
  const AdminBroadcastError(this.message);
  @override
  List<Object?> get props => [message];
}

class AdminBroadcastCubit extends Cubit<AdminBroadcastState> {
  final AdminRepository _adminRepository;

  AdminBroadcastCubit({required AdminRepository adminRepository})
      : _adminRepository = adminRepository,
        super(AdminBroadcastInitial());

  Future<void> send(AdminBroadcastRequestModel request) async {
    emit(AdminBroadcastSubmitting());
    final result = await _adminRepository.broadcastNotification(request);
    result.fold(
      (failure) => emit(AdminBroadcastError(failure.message)),
      (_) => emit(AdminBroadcastSuccess()),
    );
  }
}
