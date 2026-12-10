import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../theme/bus_booking_colors.dart';
import '../../../widgets/bus/bus_booking_components.dart';
import '../../../widgets/bus/bus_seat_map.dart';
import '../../travel_booking/controller/travel_booking_controller.dart';
import '../models/bus_models.dart';

class BusSeatSelectionScreen extends StatefulWidget {
  const BusSeatSelectionScreen({
    super.key,
    required this.listing,
    required this.criteria,
  });

  final TravelSearchListing listing;
  final TravelProductSearchCriteria criteria;

  @override
  State<BusSeatSelectionScreen> createState() => _BusSeatSelectionScreenState();
}

class _BusSeatSelectionScreenState extends State<BusSeatSelectionScreen> {
  String _deck = 'Lower deck';
  final Set<String> _selected = {};

  List<String> get _availableOnDeck => List.generate(
    15,
    (index) =>
        '${_deck == 'Lower deck' ? 'L' : 'U'}'
        '${(index ~/ 3) + 1}${String.fromCharCode(65 + (index % 3))}',
  );

  bool _isBooked(String seat) =>
      seat.endsWith('C') && seat.contains('1') ||
      seat == 'L4B' ||
      seat == 'U3C' ||
      seat == 'U5A';

  bool _isWomenSeat(String seat) =>
      seat == 'L1B' || seat == 'L3A' || seat == 'L4C' || seat == 'U2A';

  @override
  Widget build(BuildContext context) {
    final selectedTotal = _selected.length * widget.listing.price;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: BusBookingColors.navy,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: BusBookingColors.navy,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              BusPageHeader(
                title: 'Choose your berth',
                subtitle:
                    '${widget.criteria.origin} → ${widget.criteria.destination} · '
                    '${DateFormat('d MMM').format(widget.criteria.travelDate)}',
                trailing: IconButton(
                  tooltip: 'Contact support',
                  onPressed: () {},
                  icon: Icon(Icons.headset_mic_outlined, color: Colors.white),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: BusBookingColors.panel,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: ['Lower deck', 'Upper deck'].map((deck) {
                          final selected = deck == _deck;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _deck = deck),
                              child: Container(
                                height: 36,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? BusBookingColors.blue
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  deck,
                                  style: TextStyle(
                                    color: selected
                                        ? Colors.white
                                        : const Color(0xFFB7C7DA),
                                    fontSize: 12,
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const BusSeatLegend(),
                    const SizedBox(height: 16),
                    Text(
                      'Tap a berth to select it · ${widget.criteria.travelers} '
                      '${widget.criteria.travelers == 1 ? 'required' : 'required'}',
                      style: TextStyle(color: Color(0xFFA9B8CB), fontSize: 11),
                    ),
                    const SizedBox(height: 14),
                    BusSeatMap(
                      seats: _availableOnDeck,
                      selected: _selected,
                      isBooked: _isBooked,
                      isWomenSeat: _isWomenSeat,
                      onTap: _toggleSeat,
                      price: widget.listing.price,
                    ),
                    if (_selected.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: BusBookingColors.panel,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFF245170)),
                        ),
                        child: Row(
                          children: [
                            Text(
                              _selected.first,
                              style: TextStyle(
                                color: Color(0xFF54C7F3),
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Text(
                                '${_selected.length} ${_selected.length == 1 ? 'berth' : 'berths'} · '
                                '${widget.listing.details['Bus type']}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                ),
                              ),
                            ),
                            Text(
                              '₹$selectedTotal',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    const Text(
                      'Fare includes taxes & GST. No hidden charges.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFFA9B8CB), fontSize: 10),
                    ),
                  ],
                ),
              ),
              BusBottomBar(
                eyebrow:
                    '${_selected.length}/${widget.criteria.travelers} BERTHS SELECTED',
                price: '₹$selectedTotal',
                label: 'Continue',
                enabled: _selected.length == widget.criteria.travelers,
                onPressed: _continueToPassengerDetails,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggleSeat(String seat) {
    if (_isBooked(seat)) return;
    setState(() {
      if (_selected.contains(seat)) {
        _selected.remove(seat);
      } else if (_selected.length < widget.criteria.travelers) {
        _selected.add(seat);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Select ${widget.criteria.travelers} '
              '${widget.criteria.travelers == 1 ? 'berth' : 'berths'} for your passengers.',
            ),
          ),
        );
      }
    });
  }

  void _continueToPassengerDetails() {
    final seats = _selected.toList()..sort();
    final total = widget.listing.price * seats.length;
    final listing = widget.listing;
    final criteria = widget.criteria;
    final dateLabel = DateFormat('d MMM yyyy').format(criteria.travelDate);
    final draft = TravelBookingDraft(
      kind: TravelBookingKind.bus,
      title: listing.title,
      subtitle: '${criteria.origin} to ${criteria.destination}',
      imageAsset: listing.imageAsset,
      totalAmount: total,
      travelDate: criteria.travelDate,
      travellerCount: criteria.travelers,
      bookingDetails: {
        'Operator': listing.details['Operator']!,
        'Bus type': listing.details['Bus type']!,
        'Departure': listing.details['Departure']!,
        'Arrival': listing.details['Arrival']!,
        'Duration': listing.details['Duration']!,
        'Seat${seats.length == 1 ? '' : 's'}': seats.join(', '),
        'Boarding point': '${criteria.origin} Central Highway Hub',
        'Dropping point': '${criteria.destination} Main Bus Terminus',
      },
      summaryLines: [
        BookingSummaryLine(label: 'Journey date', value: dateLabel),
        BookingSummaryLine(
          label: '${seats.length} ${seats.length == 1 ? 'berth' : 'berths'}',
          value: seats.join(', '),
        ),
        BookingSummaryLine(
          label:
              'Base fare · ${seats.length} berth${seats.length == 1 ? '' : 's'}',
          value: '₹$total',
        ),
        const BookingSummaryLine(label: 'Taxes & GST', value: 'Included'),
      ],
    );
    if (!Get.isRegistered<TravelBookingController>()) {
      TravelBookingBinding().dependencies();
    }
    Get.find<TravelBookingController>().startBooking(draft);
    Navigator.of(context).pushNamed(AppRoutes.bookingTravellerDetails);
  }
}
