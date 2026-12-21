part of 'create_support_booking_bloc.dart';

sealed class CreateSupportBookingEvent extends Equatable {
  const CreateSupportBookingEvent();

  @override
  List<Object?> get props => [];
}

class SubmitCreateSupportBookingEvent extends CreateSupportBookingEvent {
  final Map<String, dynamic>? body;
  final Map<String, String>? files;

  const SubmitCreateSupportBookingEvent({this.body, this.files});

  factory SubmitCreateSupportBookingEvent.fromFields({
    required dynamic bookingId,
    required dynamic supportType,
    required dynamic message,
    dynamic ticketNumber,
    String? filePath,
  }) {
    return SubmitCreateSupportBookingEvent(
      body: {
        'booking_id': bookingId,
        'support_type': supportType,
        'message': message,
        'ticket_number': ?ticketNumber,
      },
      files: (filePath != null && filePath.isNotEmpty) ? {'file': filePath} : null,
    );
  }

  @override
  List<Object?> get props => [body, files];
}
