part of 'umrah_bloc.dart';

sealed class UmrahEvent extends Equatable {
  const UmrahEvent();

  @override
  List<Object?> get props => [];
}

// for umrah packages
class SearchUmrahPackageEvent extends UmrahEvent {
  final Map<String, dynamic>? queryParams;

  const SearchUmrahPackageEvent({this.queryParams});

  @override
  List<Object?> get props => [queryParams];
}

// for umrah packages details
class GetUmrahPackageDetailsEvent extends UmrahEvent {
  final String? slug;

  const GetUmrahPackageDetailsEvent({this.slug});

  @override
  List<Object?> get props => [slug];
}

// for book umrah package
class BookUmrahPackageEvent extends UmrahEvent {
  final BookUmrahPackageRequestEntities params;

  const BookUmrahPackageEvent({required this.params});

  @override
  List<Object?> get props => [params];
}

// for umrah booking list
class GetUmrahBookingListEvent extends UmrahEvent {
  const GetUmrahBookingListEvent();

  @override
  List<Object?> get props => [];
}

// for umrah booking details
class GetUmrahBookingDetailsEvent extends UmrahEvent {
  final String? id;

  const GetUmrahBookingDetailsEvent({this.id});

  @override
  List<Object?> get props => [id];
}
