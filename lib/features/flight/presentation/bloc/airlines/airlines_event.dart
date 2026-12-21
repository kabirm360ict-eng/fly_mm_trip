part of 'airlines_bloc.dart';

sealed class AirlinesEvent extends Equatable {
  const AirlinesEvent();

  @override
  List<Object> get props => [];
}

class GetAirlinesEvent extends AirlinesEvent {
  final int skip;
  final int limit;
  final String? name;
  final String? code;

  const GetAirlinesEvent({this.skip = 0, this.limit = 50, this.name, this.code});

  @override
  List<Object> get props => [skip, limit];
}
