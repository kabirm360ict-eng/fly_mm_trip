import 'package:equatable/equatable.dart';

abstract class GetCountryEvent extends Equatable {
  const GetCountryEvent();

  @override
  List<Object?> get props => [];
}

class FetchGetCountryEvent extends GetCountryEvent {
  final int skip;
  final int limit;
  final String? name;

  const FetchGetCountryEvent({this.skip = 0, this.limit = 20, this.name});

  @override
  List<Object?> get props => [skip, limit, name];
}
