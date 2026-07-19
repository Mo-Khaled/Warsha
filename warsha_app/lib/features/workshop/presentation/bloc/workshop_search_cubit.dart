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

  /// True when a nearby search found nothing in range and this list is the
  /// general/featured fallback shown instead of a hard empty state.
  final bool isNearbyFallback;

  const WorkshopSearchLoaded(this.workshops, {this.isNearbyFallback = false});
  @override
  List<Object?> get props => [workshops, isNearbyFallback];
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

  Future<void> search({String? query}) async {
    emit(WorkshopSearchLoading());
    final result = await _workshopRepository.searchWorkshops(query: query);
    result.fold(
      (failure) => emit(WorkshopSearchError(failure.message)),
      (workshops) => emit(WorkshopSearchLoaded(workshops)),
    );
  }

  Future<void> searchNearby(double lat, double lng, {double? radius}) async {
    emit(WorkshopSearchLoading());
    final result = await _workshopRepository.getNearbyWorkshops(
      lat,
      lng,
      radius: radius,
    );
    await result.fold(
      (failure) async => emit(WorkshopSearchError(failure.message)),
      (workshops) async {
        if (workshops.isNotEmpty) {
          emit(WorkshopSearchLoaded(workshops));
          return;
        }
        // Nothing in range — fall back to the general list rather than a
        // hard empty state, since "no nearby workshops" and "no workshops
        // at all" would otherwise look identical to the user.
        final fallback = await _workshopRepository.searchWorkshops();
        fallback.fold(
          (failure) => emit(WorkshopSearchError(failure.message)),
          (all) => emit(WorkshopSearchLoaded(all, isNearbyFallback: true)),
        );
      },
    );
  }
}
