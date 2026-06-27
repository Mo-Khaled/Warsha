import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/workshop/data/models/workshop_model.dart';
import 'package:warsha_app/features/workshop/data/repositories/workshop_repository.dart';

abstract class WorkshopSearchState extends Equatable {
  const WorkshopSearchState();
  @override
  List<Object?> get props => [];
}

class WorkshopSearchInitial extends WorkshopSearchState {}

class WorkshopSearchLoading extends WorkshopSearchState {}

class WorkshopSearchLoaded extends WorkshopSearchState {
  final List<WorkshopModel> workshops;
  const WorkshopSearchLoaded(this.workshops);
  @override
  List<Object?> get props => [workshops];
}

class WorkshopSearchError extends WorkshopSearchState {
  final String message;
  const WorkshopSearchError(this.message);
  @override
  List<Object?> get props => [message];
}

class WorkshopSearchCubit extends Cubit<WorkshopSearchState> {
  final WorkshopRepository _workshopRepository;

  WorkshopSearchCubit({required WorkshopRepository workshopRepository})
      : _workshopRepository = workshopRepository,
        super(WorkshopSearchInitial());

  Future<void> search({String? query, String? serviceId}) async {
    emit(WorkshopSearchLoading());
    final result = await _workshopRepository.searchWorkshops(
        query: query, serviceId: serviceId);
    result.fold(
      (failure) => emit(WorkshopSearchError(failure.message)),
      (workshops) => emit(WorkshopSearchLoaded(workshops)),
    );
  }

  Future<void> searchNearby(double lat, double lng, {double? radius}) async {
    emit(WorkshopSearchLoading());
    final result =
        await _workshopRepository.getNearbyWorkshops(lat, lng, radius: radius);
    result.fold(
      (failure) => emit(WorkshopSearchError(failure.message)),
      (workshops) => emit(WorkshopSearchLoaded(workshops)),
    );
  }
}
