import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/announcement/data/models/announcement_model.dart';
import 'package:warsha_app/features/announcement/data/repositories/announcement_repository.dart';

abstract class AnnouncementState extends Equatable {
  const AnnouncementState();
  @override
  List<Object?> get props => [];
}

class AnnouncementInitial extends AnnouncementState {}
class AnnouncementLoading extends AnnouncementState {}

class AnnouncementLoaded extends AnnouncementState {
  final List<AnnouncementModel> promotions;
  final List<AnnouncementModel> news;
  const AnnouncementLoaded({required this.promotions, required this.news});
  @override
  List<Object?> get props => [promotions, news];
}

class AnnouncementError extends AnnouncementState {
  final String message;
  const AnnouncementError(this.message);
  @override
  List<Object?> get props => [message];
}

class AnnouncementCubit extends Cubit<AnnouncementState> {
  final AnnouncementRepository _announcementRepository;

  AnnouncementCubit({required AnnouncementRepository announcementRepository})
      : _announcementRepository = announcementRepository,
        super(AnnouncementInitial());

  Future<void> loadAll() async {
    emit(AnnouncementLoading());
    final results = await Future.wait([
      _announcementRepository.getAnnouncements(type: 'PROMOTION'),
      _announcementRepository.getAnnouncements(type: 'NEWS'),
    ]);

    final promotions = results[0].fold(
      (failure) => null,
      (list) => list,
    );
    final news = results[1].fold(
      (failure) => null,
      (list) => list,
    );

    if (promotions == null && news == null) {
      emit(const AnnouncementError('Failed to load announcements.'));
      return;
    }

    emit(AnnouncementLoaded(promotions: promotions ?? [], news: news ?? []));
  }

  Future<void> loadWorkshopPromotions(String workshopId) async {
    emit(AnnouncementLoading());
    final result = await _announcementRepository.getAnnouncements(
      type: 'PROMOTION',
      workshopId: workshopId,
    );
    result.fold(
      (failure) => emit(AnnouncementError(failure.message)),
      (promotions) => emit(AnnouncementLoaded(promotions: promotions, news: const [])),
    );
  }
}
