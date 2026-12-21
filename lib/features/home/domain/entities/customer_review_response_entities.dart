import 'package:equatable/equatable.dart';

class CustomerReviewResponseEntities extends Equatable {
  final bool? success;
  final dynamic message;

  const CustomerReviewResponseEntities({this.success, this.message});

  @override
  List<Object?> get props => [success, message];
}
