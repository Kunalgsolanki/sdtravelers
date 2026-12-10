import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/flight_search_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_gradients.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../press_lift_card.dart';
import 'animated_flight_route.dart';

/// Boarding-pass flight result card matching the SD Travelers web spec:
///   • Airline-accent gradient ribbon with dashed runway line & boarding label
///   • Tabular-figure departure/arrival times, airport badges & animated route
///   • Baggage / refundable / urgent seats-left footer
///   • Horizontal tear-line stub with E-TICKET barcode, expandable Fares drawer,
///     and Book Ticket CTA
class FlightOfferCard extends StatefulWidget {
  const FlightOfferCard({
    super.key,
    required this.offer,
    required this.onSelect,
    this.departureDateLabel = '12 Dec 2026',
    this.cabinLabel = 'Economy',
    this.originCity,
    this.destinationCity,
    this.animateOnBuild = true,
    this.routeAnimDelay = Duration.zero,
  });

  final FlightOffer offer;
  final VoidCallback onSelect;
  final String departureDateLabel;
  final String cabinLabel;
  final String? originCity;
  final String? destinationCity;
  final bool animateOnBuild;
  final Duration routeAnimDelay;

  @override
  State<FlightOfferCard> createState() => _FlightOfferCardState();
}

class _FlightOfferCardState extends State<FlightOfferCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _routeController;
  bool _routeStarted = false;
  bool _showFares = false;
  int _selectedTierIndex = 0;

  @override
  void initState() {
    super.initState();
    _routeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_routeStarted) return;
    _routeStarted = true;

    if (!widget.animateOnBuild || MediaQuery.disableAnimationsOf(context)) {
      _routeController.value = 1.0;
      return;
    }

    Future.delayed(widget.routeAnimDelay, () {
      if (mounted) _routeController.forward();
    });
  }

  @override
  void dispose() {
    _routeController.dispose();
    super.dispose();
  }

  String get _iataCode => widget.offer.flightNumber.split(' ').first;

  Color get _airlineAccent =>
      AppColors.airline[_iataCode] ?? AppColors.skyPrimary;

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.decimalPattern('en_IN');
    final activePrice = _selectedTierIndex == 0
        ? widget.offer.price
        : widget.offer.price + 1150;
    final strikePrice = (activePrice * 1.14).round();
    final priceText = formatter.format(activePrice);
    final strikeText = formatter.format(strikePrice);

    final isNonStop = widget.offer.stops == 0;
    final seatsLeft = widget.offer.seatsLeft;

    return PressLiftCard(
      key: ValueKey('flight-offer-${widget.offer.flightNumber}'),
      onTap: widget.onSelect,
      borderRadius: AppRadius.xlBorder,
      borderColor: AppColors.cardBorder,
      hoverShadow: [
        BoxShadow(
          color: AppColors.inkNavy.withValues(alpha: 0.10),
          blurRadius: 40,
          offset: const Offset(0, 18),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Airline Ribbon ─────────────────────────────────────────────
          _AirlineRibbon(
            accent: _airlineAccent,
            iataCode: _iataCode,
            airline: widget.offer.airline,
            flightNumber: widget.offer.flightNumber,
            cabinLabel: widget.cabinLabel,
          ),
          // ── Itinerary Body ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Departure
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.offer.departureTime,
                            style: AppTypography.flightTime,
                          ),
                          const SizedBox(height: 4),
                          _AirportBadge(
                            code: widget.offer.originCode,
                            city: widget.originCity,
                          ),
                        ],
                      ),
                    ),
                    // Route & Status Pill
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                      child: SizedBox(
                        width: 106,
                        child: Column(
                          children: [
                            Text(
                              widget.offer.duration,
                              style: AppTypography.caption.copyWith(
                                color: AppColors.inkNavy,
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            const SizedBox(height: 2),
                            AnimatedFlightRoute(
                              controller: _routeController,
                              dateLabel: widget.departureDateLabel,
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: isNonStop
                                    ? AppColors.successBg
                                    : AppColors.warning.withValues(alpha: 0.12),
                                borderRadius: AppRadius.pillBorder,
                              ),
                              child: Text(
                                isNonStop
                                    ? 'Non-stop Direct'
                                    : widget.offer.stopLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption.copyWith(
                                  color: isNonStop
                                      ? AppColors.success
                                      : AppColors.warning,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Arrival
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            widget.offer.arrivalTime,
                            style: AppTypography.flightTime,
                          ),
                          const SizedBox(height: 4),
                          _AirportBadge(
                            code: widget.offer.destinationCode,
                            city: widget.destinationCity,
                            alignEnd: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                // ── Footer Metadata ───────────────────────────────────────
                const _HorizontalDashedLine(),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '7 kg cabin · 15 kg check-in',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    if (widget.offer.offerLabel != null) ...[
                      Flexible(
                        child: _OfferChip(label: widget.offer.offerLabel!),
                      ),
                      const SizedBox(width: 4),
                    ],
                    if (seatsLeft != null) _SeatsLeftBadge(seats: seatsLeft),
                  ],
                ),
              ],
            ),
          ),
          // ── Horizontal Tear Line with Notches ──────────────────────────
          const _BoardingTearDivider(),
          // ── Tear-off E-Ticket Stub & Fares Drawer ──────────────────────
          Container(
            color: AppColors.inputPanel,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    // Stub label & barcode
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'E-TICKET STUB',
                          style: AppTypography.label.copyWith(
                            color: AppColors.textMuted,
                            fontSize: 9.5,
                            letterSpacing: 1.0,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const _BarcodeStrip(),
                      ],
                    ),
                    const Spacer(),
                    // Struck-through + current tabular price
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '₹$strikeText',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textMuted,
                            fontSize: 11,
                            decoration: TextDecoration.lineThrough,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        Text(
                          '₹$priceText',
                          style: AppTypography.price.copyWith(
                            color: AppColors.inkNavy,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _showFares = !_showFares),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.mediumBorder,
                          border: Border.all(color: AppColors.borderSubtle),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _showFares ? 'Fares ▲' : 'Fares ▼',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.inkNavy,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: GestureDetector(
                        onTap: widget.onSelect,
                        child: Container(
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: AppGradients.skyAction,
                            borderRadius: AppRadius.mediumBorder,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Book Ticket  →',
                            style: AppTypography.caption.copyWith(
                              color: AppColors.surface,
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                // Expandable Fare Tiers Drawer (240 ms)
                AnimatedSize(
                  duration: AppMotion.fareDrawer,
                  curve: AppMotion.emphasized,
                  child: AnimatedOpacity(
                    opacity: _showFares ? 1 : 0,
                    duration: AppMotion.fareDrawer,
                    child: _showFares
                        ? Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.sm),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _FareTierTile(
                                    title: 'Saver',
                                    subtitle: '15 kg bag · Standard',
                                    price:
                                        '₹${formatter.format(widget.offer.price)}',
                                    selected: _selectedTierIndex == 0,
                                    onTap: () =>
                                        setState(() => _selectedTierIndex = 0),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Expanded(
                                  child: _FareTierTile(
                                    title: 'Flexi Plus',
                                    subtitle: 'Free date change · Seat',
                                    price:
                                        '₹${formatter.format(widget.offer.price + 1150)}',
                                    selected: _selectedTierIndex == 1,
                                    onTap: () =>
                                        setState(() => _selectedTierIndex = 1),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Boarding-pass sub-widgets
// ─────────────────────────────────────────────────────────────────────────────

class _AirlineRibbon extends StatelessWidget {
  const _AirlineRibbon({
    required this.accent,
    required this.iataCode,
    required this.airline,
    required this.flightNumber,
    required this.cabinLabel,
  });

  final Color accent;
  final String iataCode;
  final String airline;
  final String flightNumber;
  final String cabinLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [accent, AppColors.inkNavy],
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: AppRadius.smallBorder,
            ),
            child: Text(
              iataCode,
              style: AppTypography.monoCode.copyWith(
                color: Colors.white,
                fontSize: 10.5,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              '$airline · $flightNumber',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 12.5,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            'BOARDING PASS · ${cabinLabel.toUpperCase()}',
            style: AppTypography.label.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 9,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

class _AirportBadge extends StatelessWidget {
  const _AirportBadge({required this.code, this.city, this.alignEnd = false});

  final String code;
  final String? city;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.figmaSkyTint.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            code,
            style: AppTypography.monoCode.copyWith(
              color: AppColors.inkNavy,
              fontSize: 11,
            ),
          ),
        ),
        if (city != null) ...[
          const SizedBox(height: 2),
          Text(
            city!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: alignEnd ? TextAlign.end : TextAlign.start,
            style: AppTypography.caption.copyWith(
              color: AppColors.textMuted,
              fontSize: 11,
            ),
          ),
        ],
      ],
    );
  }
}

class _BoardingTearDivider extends StatelessWidget {
  const _BoardingTearDivider();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 14),
            child: _HorizontalDashedLine(),
          ),
          Positioned(
            left: -10,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderSubtle),
              ),
            ),
          ),
          Positioned(
            right: -10,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderSubtle),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HorizontalDashedLine extends StatelessWidget {
  const _HorizontalDashedLine();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 1.5,
      width: double.infinity,
      child: CustomPaint(
        painter: _HorizontalDashPainter(color: AppColors.borderSubtle),
      ),
    );
  }
}

class _HorizontalDashPainter extends CustomPainter {
  const _HorizontalDashPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4;
    var x = 0.0;
    const dash = 5.0;
    const gap = 4.0;
    while (x < size.width) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset(math.min(x + dash, size.width), size.height / 2),
        paint,
      );
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_HorizontalDashPainter old) => old.color != color;
}

class _BarcodeStrip extends StatelessWidget {
  const _BarcodeStrip();

  @override
  Widget build(BuildContext context) {
    const widths = [2.0, 1.0, 3.0, 1.5, 2.5, 1.0, 2.0, 3.0, 1.0, 2.0, 1.5, 2.5];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < widths.length; i++)
          Container(
            width: widths[i],
            height: 14,
            margin: const EdgeInsets.only(right: 1.5),
            color: AppColors.inkNavy.withValues(alpha: i.isEven ? 0.75 : 0.35),
          ),
      ],
    );
  }
}

class _FareTierTile extends StatelessWidget {
  const _FareTierTile({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String price;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.seatSelect,
        padding: const EdgeInsets.all(AppSpacing.xs),
        decoration: BoxDecoration(
          color: selected ? AppColors.turquoiseTint : AppColors.surface,
          borderRadius: AppRadius.mediumBorder,
          border: Border.all(
            color: selected ? AppColors.skyPrimary : AppColors.borderSubtle,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.inkNavy,
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
                  ),
                ),
                Text(
                  price,
                  style: AppTypography.caption.copyWith(
                    color: AppColors.skyPrimary,
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                color: AppColors.textMuted,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SeatsLeftBadge extends StatelessWidget {
  const _SeatsLeftBadge({required this.seats});
  final int seats;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.urgent.withValues(alpha: 0.10),
        borderRadius: AppRadius.pillBorder,
      ),
      child: Text(
        '$seats left',
        style: AppTypography.caption.copyWith(
          color: AppColors.urgent,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _OfferChip extends StatelessWidget {
  const _OfferChip({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.successBg,
        borderRadius: AppRadius.pillBorder,
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTypography.caption.copyWith(
          color: AppColors.success,
          fontSize: 9.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
