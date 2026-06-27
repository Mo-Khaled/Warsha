import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/features/booking/data/models/booking_model.dart';
import 'package:warsha_app/features/booking/data/models/create_booking_request_model.dart';

abstract class BookingRemoteDataSource {
  Future<BookingModel> createBooking(CreateBookingRequestModel request);
  Future<List<BookingModel>> getMyBookings();
  Future<BookingModel> getBooking(String id);
  Future<void> cancelBooking(String id);
  Future<List<BookingModel>> getWorkshopRequests();
  Future<void> confirmBooking(String id);
  Future<void> rejectBooking(String id);
}

class BookingRemoteDataSourceImpl implements BookingRemoteDataSource {
  final DioClient _dioClient;

  BookingRemoteDataSourceImpl({required DioClient dioClient})
      : _dioClient = dioClient;

  @override
  Future<BookingModel> createBooking(CreateBookingRequestModel request) async {
    final response = await _dioClient.dio.post(
      ApiConstants.bookings,
      data: request.toJson(),
    );
    return BookingModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<BookingModel>> getMyBookings() async {
    final response = await _dioClient.dio.get(ApiConstants.myBookings);
    return (response.data as List)
        .map((e) => BookingModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<BookingModel> getBooking(String id) async {
    final response = await _dioClient.dio.get(ApiConstants.booking(id));
    return BookingModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<void> cancelBooking(String id) async {
    await _dioClient.dio.post(ApiConstants.cancelBooking(id));
  }

  @override
  Future<List<BookingModel>> getWorkshopRequests() async {
    final response = await _dioClient.dio.get(ApiConstants.workshopRequests);
    return (response.data as List)
        .map((e) => BookingModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> confirmBooking(String id) async {
    await _dioClient.dio.post(ApiConstants.confirmBooking(id));
  }

  @override
  Future<void> rejectBooking(String id) async {
    await _dioClient.dio.post(ApiConstants.rejectBooking(id));
  }
}
