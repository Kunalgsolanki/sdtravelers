import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/booking_ticket.dart';

Future<void> saveBookingTicketPdf(BookingTicket ticket) async {
  final document = pw.Document();
  final amount = NumberFormat('#,##0', 'en_IN').format(ticket.totalAmount);
  final filename = ticket.reference.isEmpty
      ? 'sd-travelers-ticket'
      : 'sd-travelers-${ticket.reference.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '')}';

  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(40),
      build: (context) => [
        pw.Text(
          'SD TRAVELERS',
          style: pw.TextStyle(
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.blue700,
            letterSpacing: 1.2,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          _pdfText(ticket.type),
          style: pw.TextStyle(
            fontSize: 10,
            color: PdfColors.grey700,
            fontWeight: pw.FontWeight.bold,
          ),
        ),
        pw.SizedBox(height: 5),
        pw.Text(
          _pdfText(ticket.title),
          style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 4),
        pw.Text('Booking reference: ${_pdfText(ticket.reference)}'),
        pw.Divider(height: 24),
        _pdfRow('Route / details', _pdfText(ticket.routeDetails)),
        _pdfRow('Travel date', _pdfText(ticket.travelDate)),
        _pdfRow('Status', _pdfText(ticket.status)),
        for (final line in ticket.lines)
          _pdfRow(_pdfText(line.label), _pdfText(line.value)),
        if (ticket.travellers.isNotEmpty) ...[
          pw.SizedBox(height: 12),
          pw.Text(
            'TRAVELLERS',
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.grey700,
            ),
          ),
          pw.SizedBox(height: 5),
          for (final traveller in ticket.travellers)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 3),
              child: pw.Text(_pdfText(traveller)),
            ),
        ],
        pw.Divider(height: 24),
        _pdfRow('Total paid', 'INR $amount', isBold: true),
        pw.SizedBox(height: 24),
        pw.Text(
          'Keep this ticket available during your journey.',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
        ),
      ],
    ),
  );

  await Printing.layoutPdf(
    name: '$filename.pdf',
    onLayout: (_) => document.save(),
  );
}

String _pdfText(String value) => value
    .replaceAll('→', '->')
    .replaceAll('·', '-')
    .replaceAll('–', '-')
    .replaceAll('₹', 'INR ');

pw.Widget _pdfRow(String label, String value, {bool isBold = false}) {
  return pw.Padding(
    padding: const pw.EdgeInsets.symmetric(vertical: 5),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 120,
          child: pw.Text(
            label,
            style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 10),
          ),
        ),
        pw.Expanded(
          child: pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 10,
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
            ),
          ),
        ),
      ],
    ),
  );
}
