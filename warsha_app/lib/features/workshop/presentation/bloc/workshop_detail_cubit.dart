import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';
import 'package:warsha_app/features/workshop/data/repositories/workshop_repository.dart';

abstract class WorkshopDetailState extends Equatable {
  const WorkshopDetailState();
  @override
  List<Object?> get props => [];
}

class WorkshopDetailInitial extends WorkshopDetailState {}

class WorkshopDetailLoading extends WorkshopDetailState {}

class WorkshopDetailLoaded extends WorkshopDetailState {
  final WorkshopModel workshop;
  const WorkshopDetailLoaded(this.workshop);
  @override
  List<Object?> get props => [workshop];
}

class WorkshopDetailError extends WorkshopDetailState {
  final String message;
  const WorkshopDetailError(this.message);
  @override
  List<Object?> get props => [message];
}

class WorkshopDetailCubit extends Cubit<WorkshopDetailState> {
  final WorkshopRepository _workshopRepository;

  WorkshopDetailCubit({required WorkshopRepository workshopRepository})
      : _workshopRepository = workshopRepository,
        super(WorkshopDetailInitial());

  Future<void> loadWorkshop(String id) async {
    emit(WorkshopDetailLoading());
    final result = await _workshopRepository.getWorkshop(id);
    result.fold(
      (failure) => emit(WorkshopDetailError(failure.message)),
      (workshop) => emit(WorkshopDetailLoaded(workshop)),
    );
  }
}
