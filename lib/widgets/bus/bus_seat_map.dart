import 'package:material_ui/material_ui.dart';

import '../../theme/bus_booking_colors.dart';

class BusSeatMap extends StatelessWidget {
  const BusSeatMap({
    required this.seats,
    required this.selected,
    required this.isBooked,
    required this.isWomenSeat,
    required this.onTap,
    required this.price,
  });

  final List<String> seats;
  final Set<String> selected;
  final bool Function(String) isBooked;
  final bool Function(String) isWomenSeat;
  final ValueChanged<String> onTap;
  final int price;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        color: const Color(0xFF101F34),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF263B55)),
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Text(
                'FRONT DOOR',
                style: TextStyle(
                  color: Color(0xFF6ACDF0),
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Spacer(),
              Text(
                'DRIVER CABIN',
                style: TextStyle(
                  color: Color(0xFFAAB9CC),
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFF31445C)),
          ),
          ...List.generate(5, (row) {
            final start = row * 3;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(child: _seat(start)),
                  const SizedBox(width: 26),
                  Expanded(child: _seat(start + 1)),
                  const SizedBox(width: 7),
                  Expanded(child: _seat(start + 2)),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _seat(int index) {
    final seat = seats[index];
    final booked = isBooked(seat);
    final chosen = selected.contains(seat);
    final women = isWomenSeat(seat);
    final background = chosen
        ? BusBookingColors.blue
        : booked
        ? const Color(0xFF304158)
        : women
        ? const Color(0xFF462B4A)
        : const Color(0xFF182A40);
    final border = chosen
        ? BusBookingColors.blue
        : women
        ? BusBookingColors.purple
        : const Color(0xFF637991);
    return Semantics(
      button: !booked,
      selected: chosen,
      label:
          'Seat $seat, ${booked
              ? 'booked'
              : chosen
              ? 'selected'
              : 'available'}',
      child: InkWell(
        onTap: booked ? null : () => onTap(seat),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 59,
          padding: const EdgeInsets.symmetric(vertical: 5),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 26,
                height: 5,
                decoration: BoxDecoration(
                  color: chosen
                      ? const Color(0xFF9BE5FF)
                      : women
                      ? const Color(0xFFB66AA6)
                      : const Color(0xFF536980),
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              Text(
                seat,
                style: TextStyle(
                  color: booked ? const Color(0xFF8293A9) : Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '₹$price',
                style: TextStyle(
                  color: booked
                      ? const Color(0xFF8293A9)
                      : const Color(0xFFB6C5D8),
                  fontSize: 7,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BusSeatLegend extends StatelessWidget {
  const BusSeatLegend();

  @override
  Widget build(BuildContext context) {
    return const Wrap(
      alignment: WrapAlignment.spaceBetween,
      runSpacing: 8,
      children: [
        BusSeatLegendItem(
          color: Color(0xFF182A40),
          border: Color(0xFF637991),
          label: 'Available',
        ),
        BusSeatLegendItem(
          color: BusBookingColors.blue,
          border: BusBookingColors.blue,
          label: 'Selected',
        ),
        BusSeatLegendItem(
          color: Color(0xFF462B4A),
          border: BusBookingColors.purple,
          label: 'Women',
        ),
        BusSeatLegendItem(
          color: Color(0xFF304158),
          border: Color(0xFF304158),
          label: 'Booked',
        ),
      ],
    );
  }
}

class BusSeatLegendItem extends StatelessWidget {
  const BusSeatLegendItem({
    required this.color,
    required this.border,
    required this.label,
  });

  final Color color;
  final Color border;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: border),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: TextStyle(color: Color(0xFFB5C4D7), fontSize: 9)),
      ],
    );
  }
}
