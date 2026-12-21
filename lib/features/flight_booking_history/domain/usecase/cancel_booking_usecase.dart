import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/cancel_booking_entities.dart';
import '../repositories/cancel_booking_repository.dart';

@injectable
class CancelBookingUseCase {
  final CancelBookingRepository repository;

  CancelBookingUseCase(this.repository);
  Future<Either<Failure, CancelBookingEntities>> call(CancelBookingParams params) async {
    return await repository.cancelBooking(params.id);
  }
}

class CancelBookingParams extends Equatable {
  final dynamic id;

  const CancelBookingParams({this.id});

  @override
  List<Object?> get props => [id];
}
