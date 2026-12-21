import 'package:equatable/equatable.dart';

class SslPaymentResponseEntities extends Equatable {
  final bool? success;
  final dynamic redirectUrl;

  const SslPaymentResponseEntities({this.success, this.redirectUrl});

  @override
  List<Object?> get props => [success, redirectUrl];
}
