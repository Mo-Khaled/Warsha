import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/state/domain_refresh_notifier.dart';
import 'package:warsha_app/core/models/user_model.dart';
import 'package:warsha_app/features/user/data/models/update_profile_request_model.dart';
import 'package:warsha_app/features/user/data/repositories/user_repository_impl.dart';

// â”€â”€ States â”€â”€

abstract class UserState extends Equatable {
  const UserState();
  @override
  List<Object?> get props => [];
}

class UserInitial extends UserState {}

class UserLoading extends UserState {}

class UserLoaded extends UserState {
  final UserModel user;
  final bool isUploadingPhoto;
  const UserLoaded(this.user, {this.isUploadingPhoto = false});
  @override
  List<Object?> get props => [user, isUploadingPhoto];
}

class UserError extends UserState {
  final String message;
  const UserError(this.message);
  @override
  List<Object?> get props => [message];
}

class UserAccountDeletionRequested extends UserState {}

// â”€â”€ Cubit â”€â”€

class UserCubit extends Cubit<UserState> {
  final UserRepository _userRepository;
  final DomainRefreshNotifier _refreshNotifier;

  UserCubit({
    required UserRepository userRepository,
    required DomainRefreshNotifier refreshNotifier,
  }) : _userRepository = userRepository,
       _refreshNotifier = refreshNotifier,
       super(UserInitial());

  Future<void> loadUser() async {
    emit(UserLoading());
    final result = await _userRepository.getMe();
    result.fold((failure) => emit(UserError(failure.message)), (user) {
      emit(UserLoaded(user));
    });
  }

  Future<void> updateProfile({
    String? fullName,
    String? nameAr,
    String? profileImage,
  }) async {
    emit(UserLoading());
    final result = await _userRepository.updateProfile(
      UpdateProfileRequestModel(
        fullName: fullName,
        nameAr: nameAr,
        profileImage: profileImage,
      ),
    );
    result.fold((failure) => emit(UserError(failure.message)), (user) {
      _refreshNotifier.notify(RefreshDomain.profile);
      emit(UserLoaded(user));
    });
  }

  Future<void> uploadProfilePhoto(File imageFile) async {
    final currentState = state;
    if (currentState is! UserLoaded) return;
    emit(UserLoaded(currentState.user, isUploadingPhoto: true));
    final result = await _userRepository.uploadProfilePhoto(imageFile);
    result.fold(
      (failure) => emit(UserError(failure.message)),
      (user) {
        _refreshNotifier.notify(RefreshDomain.profile);
        emit(UserLoaded(user));
      },
    );
  }

  Future<void> deleteAccount() async {
    emit(UserLoading());
    final result = await _userRepository.deleteAccount();
    result.fold(
      (failure) => emit(UserError(failure.message)),
      (_) => emit(UserAccountDeletionRequested()),
    );
  }
}
