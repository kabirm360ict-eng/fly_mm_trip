import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/errors/failures.dart';
import '../entities/send_message_response_entities.dart';
import '../repositories/booking_support_repositories.dart';

@lazySingleton
class SendMessageUseCase {
  final BookingSupportRepositories repository;

  SendMessageUseCase(this.repository);

  Future<Either<Failure, SendMessageResponseEntities>> call({
    required dynamic id,
    Map<String, dynamic>? body,
    Map<String, String>? files,
  }) async {
    return await repository.sendMessage(id: id, body: body, files: files);
  }
}
