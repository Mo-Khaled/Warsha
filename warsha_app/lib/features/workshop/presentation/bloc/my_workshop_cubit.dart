import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/core/state/domain_refresh_notifier.dart';
import 'package:warsha_app/features/workshop/data/models/create_workshop_request_model.dart';
import 'package:warsha_app/features/workshop/data/models/set_working_hours_request_model.dart';
import 'package:warsha_app/features/workshop/data/models/update_workshop_request_model.dart';
import 'package:warsha_app/features/workshop/data/models/working_hours_model.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_branch_model.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';
import 'package:warsha_app/features/workshop/data/repositories/workshop_repository.dart';

abstract class MyWorkshopState extends Equatable {
  const MyWorkshopState();
  @override
  List<Object?> get props => [];
}

class MyWorkshopInitial extends MyWorkshopState {}

class MyWorkshopLoading extends MyWorkshopState {}

class MyWorkshopLoaded extends MyWorkshopState {
  final WorkshopModel workshop;
  final List<WorkingHoursModel> workingHours;
  const MyWorkshopLoaded(this.workshop, {this.workingHours = const []});
  @override
  List<Object?> get props => [workshop, workingHours];
}

class MyWorkshopNotFound extends MyWorkshopState {}

class MyWorkshopError extends MyWorkshopState {
  final String message;
  const MyWorkshopError(this.message);
  @override
  List<Object?> get props => [message];
}

class MyWorkshopCubit extends Cubit<MyWorkshopState> {
  final WorkshopRepository _workshopRepository;
  final DomainRefreshNotifier _refreshNotifier;

  MyWorkshopCubit({
    required WorkshopRepository workshopRepository,
    required DomainRefreshNotifier refreshNotifier,
  }) : _workshopRepository = workshopRepository,
       _refreshNotifier = refreshNotifier,
       super(MyWorkshopInitial());

  Future<void> loadMyWorkshop() async {
    emit(MyWorkshopLoading());
    final result = await _workshopRepository.getMyWorkshop();
    await result.fold(
      (failure) async {
        if (failure is NotFoundFailure) {
          emit(MyWorkshopNotFound());
        } else {
          emit(MyWorkshopError(failure.message));
        }
      },
      (workshop) async {
        final hoursResult = await _workshopRepository.getWorkingHours(
          workshop.id,
        );
        final hours = hoursResult.fold((_) => <WorkingHoursModel>[], (h) => h);
        emit(MyWorkshopLoaded(workshop, workingHours: hours));
      },
    );
  }

  Future<void> createWorkshop(
    CreateWorkshopRequestModel request, {
    File? imageFile,
  }) async {
    emit(MyWorkshopLoading());
    final result = await _workshopRepository.createWorkshop(request);
    await result.fold(
      (failure) async => emit(MyWorkshopError(failure.message)),
      (workshop) async {
        _refreshNotifier.notify(RefreshDomain.workshop);
        await _uploadPhotoThenReload(workshop.id, imageFile);
      },
    );
  }

  Future<void> updateWorkshop(
    String id,
    UpdateWorkshopRequestModel request, {
    File? imageFile,
  }) async {
    emit(MyWorkshopLoading());
    final result = await _workshopRepository.updateWorkshop(id, request);
    await result.fold(
      (failure) async => emit(MyWorkshopError(failure.message)),
      (_) async => await _uploadPhotoThenReload(id, imageFile),
    );
  }

  Future<void> deletePhoto(String workshopId, String photoId) async {
    final result = await _workshopRepository.deletePhoto(workshopId, photoId);
    await result.fold(
      (failure) async => emit(MyWorkshopError(failure.message)),
      (_) async => await loadMyWorkshop(),
    );
  }

  Future<void> _uploadPhotoThenReload(
    String workshopId,
    File? imageFile,
  ) async {
    if (imageFile == null) {
      await loadMyWorkshop();
      return;
    }
    final uploadResult = await _workshopRepository.uploadPhoto(
      workshopId,
      imageFile,
    );
    await uploadResult.fold(
      (failure) async => emit(MyWorkshopError(failure.message)),
      (_) async => await loadMyWorkshop(),
    );
  }

  Future<void> toggleOpen(String id) async {
    final result = await _workshopRepository.toggleOpen(id);
    await result.fold(
      (failure) async => emit(MyWorkshopError(failure.message)),
      (_) async => await loadMyWorkshop(),
    );
  }

  Future<void> resubmit(String id) async {
    emit(MyWorkshopLoading());
    final result = await _workshopRepository.resubmit(id);
    await result.fold(
      (failure) async => emit(MyWorkshopError(failure.message)),
      (_) async => await loadMyWorkshop(),
    );
  }

  Future<void> saveWorkingHours(
    String id,
    List<WorkingHoursModel> hours,
  ) async {
    emit(MyWorkshopLoading());
    final result = await _workshopRepository.setWorkingHours(
      id,
      SetWorkingHoursRequestModel(workingHours: hours),
    );
    await result.fold(
      (failure) async => emit(MyWorkshopError(failure.message)),
      (_) async => await loadMyWorkshop(),
    );
  }

  Future<void> createBranch(
    String id,
    CreateWorkshopBranchRequestModel request,
  ) async {
    emit(MyWorkshopLoading());
    final result = await _workshopRepository.createBranch(id, request);
    await result.fold(
      (failure) async => emit(MyWorkshopError(failure.message)),
      (_) async => await loadMyWorkshop(),
    );
  }

  Future<void> updateBranch(
    String id,
    String branchId,
    UpdateWorkshopBranchRequestModel request,
  ) async {
    emit(MyWorkshopLoading());
    final result = await _workshopRepository.updateBranch(
      id,
      branchId,
      request,
    );
    await result.fold(
      (failure) async => emit(MyWorkshopError(failure.message)),
      (_) async => await loadMyWorkshop(),
    );
  }

  Future<void> deleteBranch(String id, String branchId) async {
    emit(MyWorkshopLoading());
    final result = await _workshopRepository.deleteBranch(id, branchId);
    await result.fold(
      (failure) async => emit(MyWorkshopError(failure.message)),
      (_) async => await loadMyWorkshop(),
    );
  }
}
