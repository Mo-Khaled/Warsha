import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/booking/data/models/booking_model.dart';
import 'package:warsha_app/features/booking/data/repositories/booking_repository.dart';

abstract class BookingDetailState extends Equatable {
  const BookingDetailState();
  @override
  List<Object?> get props => [];
}

class BookingDetailInitial extends BookingDetailState {}

class BookingDetailLoading extends BookingDetailState {}

class BookingDetailLoaded extends BookingDetailState {
  final BookingModel booking;
  const BookingDetailLoaded(this.booking);
  @override
  List<Object?> get props => [booking];
}

class BookingDetailError extends BookingDetailState {
  final String message;
  const BookingDetailError(this.message);
  @override
  List<Object?> get props => [message];
}

class BookingDetailCubit extends Cubit<BookingDetailState> {
  final BookingRepository _bookingRepository;

  BookingDetailCubit({required BookingRepository bookingRepository})
      : _bookingRepository = bookingRepository,
        super(BookingDetailInitial());

  Future<void> loadBooking(String id) async {
    emit(BookingDetailLoading());
    final result = await _bookingRepository.getBooking(id);
    result.fold(
      (failure) => emit(BookingDetailError(failure.message)),
      (booking) => emit(BookingDetailLoaded(booking)),
    );
  }
}
