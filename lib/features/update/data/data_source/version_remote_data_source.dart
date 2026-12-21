import 'dart:convert';
import 'package:dartz/dartz.dart';
import '../../../../core/constant/app_urls.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_client.dart';
import '../models/version_response_model.dart';

class VersionRemoteDataSource {
  static Future<Either<Failure, VersionResponseModel>> fetchVersion() async {
    try {
      final result = await getIt<ApiClient>().get(url: AppUrls.versionManager);
      if (result is Map<String, dynamic>) {
        return Right(VersionResponseModel.fromJson(result));
      } else if (result is String) {
        return Right(versionResponseModelFromJson(result));
      } else {
        return Right(versionResponseModelFromJson(jsonEncode(result)));
      }
    } catch (e, stackTrace) {
      return Left(handleException(e, stackTrace));
    }
  }
}
