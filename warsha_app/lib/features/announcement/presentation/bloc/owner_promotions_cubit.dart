import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/announcement/data/models/announcement_model.dart';
import 'package:warsha_app/features/announcement/data/models/workshop_announcement_request_model.dart';
import 'package:warsha_app/features/announcement/data/repositories/announcement_repository.dart';

abstract class OwnerPromotionsState extends Equatable {
  const OwnerPromotionsState();
  @override
  List<Object?> get props => [];
}

class OwnerPromotionsInitial extends OwnerPromotionsState {}
class OwnerPromotionsLoading extends OwnerPromotionsState {}

class OwnerPromotionsLoaded extends OwnerPromotionsState {
  final List<AnnouncementModel> promotions;
  const OwnerPromotionsLoaded(this.promotions);
  @override
  List<Object?> get props => [promotions];
}

class OwnerPromotionsError extends OwnerPromotionsState {
  final String message;
  const OwnerPromotionsError(this.message);
  @override
  List<Object?> get props => [message];
}

class OwnerPromotionsCubit extends Cubit<OwnerPromotionsState> {
  final AnnouncementRepository _announcementRepository;

  OwnerPromotionsCubit({required AnnouncementRepository announcementRepository})
      : _announcementRepository = announcementRepository,
        super(OwnerPromotionsInitial());

  Future<void> loadMyPromotions() async {
    emit(OwnerPromotionsLoading());
    final result = await _announcementRepository.getMyAnnouncements();
    result.fold(
      (failure) => emit(OwnerPromotionsError(failure.message)),
      (promotions) => emit(OwnerPromotionsLoaded(promotions)),
    );
  }

  Future<void> createPromotion(WorkshopAnnouncementRequestModel request) async {
    final result = await _announcementRepository.createMyAnnouncement(request);
    await result.fold(
      (failure) async => emit(OwnerPromotionsError(failure.message)),
      (_) async => await loadMyPromotions(),
    );
  }

  Future<void> updatePromotion(
    String id,
    WorkshopAnnouncementRequestModel request,
  ) async {
    final result = await _announcementRepository.updateMyAnnouncement(id, request);
    await result.fold(
      (failure) async => emit(OwnerPromotionsError(failure.message)),
      (_) async => await loadMyPromotions(),
    );
  }

  Future<void> deletePromotion(String id) async {
    final result = await _announcementRepository.deleteMyAnnouncement(id);
    await result.fold(
      (failure) async => emit(OwnerPromotionsError(failure.message)),
      (_) async => await loadMyPromotions(),
    );
  }
}
