import 'package:flutter/material.dart';
import '../../domain/entities/get_flight_booking_list_entities.dart';

class StatusChip extends StatelessWidget {
  final Status? status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;
    String text;

    switch (status) {
      case Status.BOOKED:
        bgColor = Colors.blue.shade50;
        textColor = Colors.blue.shade700;
        text = 'Booked';
        break;
      case Status.BOOKING_IN_PROCESS:
      case Status.TICKET_IN_PROCESS:
        bgColor = Colors.teal.shade50;
        textColor = Colors.teal.shade700;
        text = status == Status.BOOKING_IN_PROCESS ? 'Booking In Process' : 'Ticket In Process';
        break;
      case Status.BOOKING_CANCELLED:
      case Status.CANCELLED:
      case Status.VOIDED:
        bgColor = Colors.red.shade50;
        textColor = Colors.red.shade700;
        text = status == Status.VOIDED ? 'VOIDED' : 'Cancelled';
        break;
      case Status.PAID:
      case Status.ISSUED:
        bgColor = Colors.green.shade50;
        textColor = Colors.green.shade700;
        text = status == Status.PAID ? 'Paid' : 'Issued';
        break;
      case Status.PENDING:
      case Status.ON_HOLD:
      case Status.TICKET_HOLD:
        bgColor = Colors.orange.shade50;
        textColor = Colors.orange.shade800;
        text = status == Status.PENDING
            ? 'Pending'
            : (status == Status.ON_HOLD ? 'On Hold' : 'Ticket Hold');
        break;
      case Status.REFUNDED:
        bgColor = Colors.purple.shade50;
        textColor = Colors.purple.shade700;
        text = 'Refunded';
        break;
      case Status.REISSUED:
        bgColor = Colors.indigo.shade50;
        textColor = Colors.indigo.shade700;
        text = 'Reissued';
        break;
      default:
        bgColor = Colors.grey.shade100;
        textColor = Colors.grey.shade700;
        text = status?.toString().split('.').last ?? 'Unknown';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20)),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: textColor, letterSpacing: 0.5),
      ),
    );
  }
}
