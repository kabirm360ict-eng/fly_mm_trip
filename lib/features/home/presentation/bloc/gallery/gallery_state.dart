part of 'gallery_bloc.dart';

sealed class GalleryState extends Equatable {
  const GalleryState();

  @override
  List<Object?> get props => [];
}

final class GalleryInitial extends GalleryState {}

final class GalleryLoadingState extends GalleryState {}

final class GallerySuccessState extends GalleryState {
  final GalleryResponseEntities galleryResponseEntities;

  const GallerySuccessState({required this.galleryResponseEntities});

  @override
  List<Object?> get props => [galleryResponseEntities];
}

final class GalleryFailureState extends GalleryState {
  final String message;

  const GalleryFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
