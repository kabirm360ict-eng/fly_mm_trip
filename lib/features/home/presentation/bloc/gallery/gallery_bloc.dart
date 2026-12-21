import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../domain/entities/gallery_response_entities.dart';
import '../../../domain/usecases/gallery_usecase.dart';

part 'gallery_event.dart';
part 'gallery_state.dart';

@injectable
class GalleryBloc extends Bloc<GalleryEvent, GalleryState> {
  final GalleryUsecase galleryUsecase;

  GalleryBloc(this.galleryUsecase) : super(GalleryInitial()) {
    on<GetGalleryEvent>(_onGetGallery);
  }

  Future<void> _onGetGallery(GetGalleryEvent event, Emitter<GalleryState> emit) async {
    emit(GalleryLoadingState());
    final result = await galleryUsecase.galleryList();
    result.fold(
      (failure) => emit(GalleryFailureState(message: failure.message)),
      (response) => emit(GallerySuccessState(galleryResponseEntities: response)),
    );
  }
}
