import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/booking_ticket.dart';
import '../../services/booking_ticket_pdf_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

class BookingTicketDialog extends StatefulWidget {
  const BookingTicketDialog({super.key, required this.ticket, this.onCancel});

  final BookingTicket ticket;
  final VoidCallback? onCancel;

  @override
  State<BookingTicketDialog> createState() => _BookingTicketDialogState();
}

class _BookingTicketDialogState extends State<BookingTicketDialog> {
  var _isSaving = false;

  Future<void> _savePdf() async {
    setState(() => _isSaving = true);
    try {
      await saveBookingTicketPdf(widget.ticket);
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not create ticket PDF: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticket = widget.ticket;
    final isCancelled = ticket.status == 'CANCELLED';

    return Dialog(
      insetPadding: const EdgeInsets.all(AppSpacing.md),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.xlBorder),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 520,
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SD TRAVELERS ${ticket.type}',
                          style: AppTypography.label.copyWith(
                            color: AppColors.skyPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          ticket.title,
                          style: AppTypography.heading3.copyWith(
                            color: AppColors.inkNavy,
                          ),
                        ),
                        Text(
                          'Ref: ${ticket.reference}',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close ticket',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded),
                  ),
                ],
              ),
              Divider(height: AppSpacing.lg),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _TicketDetailRow(
                        label: 'Route / Details',
                        value: ticket.routeDetails,
                      ),
                      _TicketDetailRow(
                        label: 'Travel date',
                        value: ticket.travelDate,
                      ),
                      _TicketDetailRow(
                        label: 'Status',
                        value: ticket.status,
                        valueColor: isCancelled
                            ? AppColors.error
                            : AppColors.success,
                      ),
                      for (final line in ticket.lines)
                        _TicketDetailRow(label: line.label, value: line.value),
                      if (ticket.travellers.isNotEmpty)
                        _TicketDetailRow(
                          label: 'Travellers',
                          value: ticket.travellers.join(', '),
                        ),
                    ],
                  ),
                ),
              ),
              Divider(height: AppSpacing.lg),
              _TicketDetailRow(
                label: 'Total paid',
                value: NumberFormat.currency(
                  locale: 'en_IN',
                  symbol: '₹',
                  decimalDigits: 0,
                ).format(ticket.totalAmount),
                bold: true,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  if (widget.onCancel != null) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSaving
                            ? null
                            : () {
                                Navigator.of(context).pop();
                                widget.onCancel?.call();
                              },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.deepOcean,
                          side: BorderSide(color: AppColors.deepOcean),
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadius.mediumBorder,
                          ),
                        ),
                        child: Text(
                          'Cancel Booking',
                          style: AppTypography.caption.copyWith(fontSize: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: _isSaving ? null : _savePdf,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.deepOcean,
                        foregroundColor: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadius.mediumBorder,
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              'Print / Save PDF',
                              style: AppTypography.caption.copyWith(
                                fontSize: 12,
                                color: AppColors.surface,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketDetailRow extends StatelessWidget {
  const _TicketDetailRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTypography.bodySmall.copyWith(
                color: valueColor ?? AppColors.inkNavy,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
