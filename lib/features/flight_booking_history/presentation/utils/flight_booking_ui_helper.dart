import '../../domain/entities/get_flight_booking_list_entities.dart';

class FlightBookingUiHelper {
  static const List<Status?> filterOptions = [
    null,
    Status.BOOKED,
    Status.PENDING,
    Status.BOOKING_IN_PROCESS,
    Status.TICKET_IN_PROCESS,
    Status.ON_HOLD,
    Status.ISSUED,
    Status.PAID,
    Status.REISSUED,
    Status.REFUNDED,
    Status.CANCELLED,
    Status.VOIDED,
  ];

  static String getStatusString(Status status) {
    switch (status) {
      case Status.BOOKED:
        return 'Booked';
      case Status.BOOKING_IN_PROCESS:
        return 'Booking In Process';
      case Status.BOOKING_CANCELLED:
      case Status.CANCELLED:
        return 'Cancelled';
      case Status.PAID:
        return 'Paid';
      case Status.ISSUED:
        return 'Issued';
      case Status.VOIDED:
        return 'Voided';
      case Status.REFUNDED:
        return 'Refunded';
      case Status.REISSUED:
        return 'Reissued';
      case Status.ON_HOLD:
        return 'On Hold';
      case Status.TICKET_HOLD:
        return 'Ticket Hold';
      case Status.PENDING:
        return 'Pending';
      case Status.TICKET_IN_PROCESS:
        return 'Ticket In Process';
    }
  }
}
