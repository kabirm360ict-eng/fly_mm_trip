part of 'visa_bloc.dart';

sealed class VisaEvent extends Equatable {
  const VisaEvent();

  @override
  List<Object> get props => [];
}

class GetVisaCountriesEvent extends VisaEvent {
  final int skip;
  final int limit;

  const GetVisaCountriesEvent({this.skip = 0, this.limit = 50});

  @override
  List<Object> get props => [skip, limit];
}

class GetVisaTypesEvent extends VisaEvent {
  const GetVisaTypesEvent();

  @override
  List<Object> get props => [];
}

class GetVisaListEvent extends VisaEvent {
  final String countryId;
  final String visaType;

  const GetVisaListEvent({required this.countryId, required this.visaType});

  @override
  List<Object> get props => [countryId, visaType];
}

class GetSingleVisaEvent extends VisaEvent {
  final String id;

  const GetSingleVisaEvent({required this.id});

  @override
  List<Object> get props => [id];
}

class CreateVisaApplicationEvent extends VisaEvent {
  final Map<String, dynamic> body;
  final Map<String, String> files;

  const CreateVisaApplicationEvent({required this.body, required this.files});

  @override
  List<Object> get props => [body, files];
}

class VisaApplicationListEvent extends VisaEvent {
  const VisaApplicationListEvent();

  @override
  List<Object> get props => [];
}

class VisaApplicationDetailsEvent extends VisaEvent {
  final String id;

  const VisaApplicationDetailsEvent({required this.id});

  @override
  List<Object> get props => [id];
}
