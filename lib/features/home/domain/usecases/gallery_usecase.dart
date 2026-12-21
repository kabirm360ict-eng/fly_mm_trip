import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../entities/gallery_response_entities.dart';
import '../repositories/home_repositories.dart';

@injectable
class GalleryUsecase {
  final HomeRepositories homeRepositories;

  GalleryUsecase({required this.homeRepositories});

  Future<Either<Failure, GalleryResponseEntities>> galleryList() async {
    return await homeRepositories.galleryList();
  }
}
