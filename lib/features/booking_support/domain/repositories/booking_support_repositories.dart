import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/create_support_booking_response_entities.dart';
import '../entities/get_booking_support_details_entities.dart';
import '../entities/get_booking_support_list_entities.dart';
import '../entities/send_message_response_entities.dart';

abstract class BookingSupportRepositories {
  Future<Either<Failure, GetbookingSupportListEntities>> getBookingSupportList();
  Future<Either<Failure, GetbookingSupportDetailsEntities>> getBookingSupportDetails(dynamic id);
  Future<Either<Failure, SendMessageResponseEntities>> sendMessage({
    required dynamic id,
    Map<String, dynamic>? body,
    Map<String, String>? files,
  });
  Future<Either<Failure, CreateSupportBookingResponseEntities>> createSupportBooking({
    Map<String, dynamic>? body,
    Map<String, String>? files,
  });
}
