import 'package:equatable/equatable.dart';

class MatchOtpResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;
  final dynamic token;

  const MatchOtpResponseEntities({this.success, this.message, this.token});
  @override
  List<Object?> get props => [success, message, token];
}
