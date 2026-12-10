import 'package:intl/intl.dart';

import 'flight_booking_models.dart';
import 'travel_booking_draft.dart';

class BookingTicketLine {
  const BookingTicketLine(this.label, this.value);

  final String label;
  final String value;
}

class BookingTicket {
  const BookingTicket({
    required this.type,
    required this.title,
    required this.reference,
    required this.routeDetails,
    required this.travelDate,
    required this.status,
    required this.totalAmount,
    required this.lines,
    required this.travellers,
  });

  final String type;
  final String title;
  final String reference;
  final String routeDetails;
  final String travelDate;
  final String status;
  final int totalAmount;
  final List<BookingTicketLine> lines;
  final List<String> travellers;

  factory BookingTicket.fromFlight(FlightBookingRecord booking) {
    final flight = booking.flight;
    return BookingTicket(
      type: 'FLIGHT E-TICKET',
      title: '${flight.airline} ${flight.flightNumber}',
      reference: booking.bookingId,
      routeDetails: '${flight.departure} → ${flight.arrival}',
      travelDate: booking.travelDate,
      status: booking.status == BookingLifecycleStatus.cancelled
          ? 'CANCELLED'
          : 'CONFIRMED',
      totalAmount: booking.fareBreakdown.total,
      lines: [
        BookingTicketLine('PNR', booking.pnr),
        BookingTicketLine('Departure', flight.departureTime),
        BookingTicketLine('Arrival', flight.arrivalTime),
        BookingTicketLine('Duration', flight.duration),
        BookingTicketLine('Travel class', flight.cabinClass),
        BookingTicketLine('Baggage', booking.baggage.join(', ')),
      ],
      travellers: [
        for (var index = 0; index < booking.travellers.length; index++)
          booking.travellers[index].fullName.isEmpty
              ? 'Traveller ${index + 1}'
              : booking.travellers[index].fullName,
      ],
    );
  }

  factory BookingTicket.fromTravel(TravelBookingDraft booking) {
    final date = DateFormat('d MMM yyyy').format(booking.travelDate);
    final lines = <BookingTicketLine>[
      ...booking.summaryLines.map(
        (line) => BookingTicketLine(line.label, line.value),
      ),
      ...booking.bookingDetails.entries.map(
        (entry) => BookingTicketLine(entry.key, entry.value),
      ),
    ];
    return BookingTicket(
      type: '${booking.kind.label.toUpperCase()} VOUCHER',
      title: booking.title,
      reference: booking.bookingId,
      routeDetails: booking.subtitle,
      travelDate: date,
      status: booking.status == TravelBookingStatus.cancelled
          ? 'CANCELLED'
          : 'CONFIRMED',
      totalAmount: booking.totalAmount,
      lines: lines,
      travellers: booking.travellerNames.isNotEmpty
          ? booking.travellerNames
          : List.generate(
              booking.travellerCount,
              (index) => 'Traveller ${index + 1}',
            ),
    );
  }
}
