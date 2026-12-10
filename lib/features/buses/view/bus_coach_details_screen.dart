import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_typography.dart';
import '../../../theme/bus_booking_colors.dart';
import '../../../widgets/bus/bus_booking_components.dart';
import '../../../widgets/bus/bus_coach_components.dart';
import '../models/bus_models.dart';
import 'bus_seat_selection_screen.dart';

class BusCoachDetailsScreen extends StatefulWidget {
  const BusCoachDetailsScreen({
    super.key,
    required this.listing,
    required this.criteria,
  });

  final TravelSearchListing listing;
  final TravelProductSearchCriteria criteria;

  @override
  State<BusCoachDetailsScreen> createState() => _BusCoachDetailsScreenState();
}

class _BusCoachDetailsScreenState extends State<BusCoachDetailsScreen> {
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final listing = widget.listing;
    final criteria = widget.criteria;
    final date = DateFormat('d MMM').format(criteria.travelDate);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: BusBookingColors.navy,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: BusBookingColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              BusPageHeader(
                title: 'Your royal coach',
                subtitle:
                    '${criteria.origin} → ${criteria.destination} · $date',
                trailing: IconButton(
                  tooltip: _saved ? 'Remove from saved' : 'Save coach',
                  onPressed: () => setState(() => _saved = !_saved),
                  icon: Icon(
                    _saved
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: Colors.white,
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    Container(
                      height: 238,
                      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF07131F), Color(0xFF12354D)],
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Image.asset(
                              listing.imageAsset,
                              key: const ValueKey('bus-coach-hero-image'),
                              fit: BoxFit.cover,
                              semanticLabel: listing.title,
                              errorBuilder: (_, _, _) => const Center(
                                child: Icon(
                                  Icons.directions_bus_filled_rounded,
                                  size: 150,
                                  color: Color(0xFF65C5E7),
                                ),
                              ),
                            ),
                          ),
                          const Positioned.fill(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Color(0x2207131F),
                                    Color(0x0007131F),
                                    Color(0xAA07131F),
                                  ],
                                  stops: [0, 0.48, 1],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 12,
                            top: 12,
                            child: BusDetailBadge(
                              '${listing.details['Available seats']} berths available',
                            ),
                          ),
                          Positioned(
                            left: 14,
                            bottom: 13,
                            child: Text(
                              'Air suspension · Ambient LED cabin',
                              style: AppTypography.caption.copyWith(
                                color: Colors.white.withValues(alpha: 0.82),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(listing.title, style: AppTypography.heading3),
                          const SizedBox(height: 3),
                          Text(
                            listing.details['Bus type']!,
                            style: AppTypography.bodySmall,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const BusRatingBadge(),
                              const SizedBox(width: 8),
                              Text(
                                '${listing.details['Rating']} · 310 reviews',
                                style: AppTypography.caption,
                              ),
                              const Spacer(),
                              const Text(
                                'ROYAL COACH',
                                style: TextStyle(
                                  color: Color(0xFFAF7600),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          BusJourneyTimeCard(
                            listing: listing,
                            criteria: criteria,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Comfort, taken care of',
                            style: AppTypography.cardHeading,
                          ),
                          const SizedBox(height: 12),
                          const Wrap(
                            runSpacing: 12,
                            spacing: 10,
                            children: [
                              BusComfortTag(
                                icon: Icons.navigation_rounded,
                                label: 'Live GPS',
                              ),
                              BusComfortTag(
                                icon: Icons.power_rounded,
                                label: 'USB-C charging',
                              ),
                              BusComfortTag(
                                icon: Icons.bed_outlined,
                                label: 'Blanket & pillow',
                              ),
                              BusComfortTag(
                                icon: Icons.lightbulb_outline_rounded,
                                label: 'Reading light',
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE6F7F2),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.verified_user_outlined,
                                  color: Color(0xFF009879),
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'SD Travelers Safety Shield',
                                        style: TextStyle(
                                          color: Color(0xFF00866D),
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                        ),
                                      ),
                                      SizedBox(height: 3),
                                      Text(
                                        'Sanitized berths · Verified professional drivers',
                                        style: TextStyle(
                                          color: Color(0xFF478E80),
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              BusBottomBar(
                eyebrow: 'PER PERSON',
                price: 'From ₹${listing.price}',
                label: 'Choose seats',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BusSeatSelectionScreen(
                      listing: listing,
                      criteria: criteria,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
