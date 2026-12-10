import 'package:material_ui/material_ui.dart';

import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

class TravelLocationPickerSheet extends StatefulWidget {
  const TravelLocationPickerSheet({
    super.key,
    required this.title,
    required this.locations,
  });

  final String title;
  final List<String> locations;

  @override
  State<TravelLocationPickerSheet> createState() =>
      _TravelLocationPickerSheetState();
}

class _TravelLocationPickerSheetState extends State<TravelLocationPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final locations = widget.locations
        .where(
          (location) => location.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.65,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            AppSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.title, style: AppTypography.sectionHeading),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search_rounded),
                  hintText: 'Search a city',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: ListView.builder(
                  itemCount: locations.length,
                  itemBuilder: (context, index) => ListTile(
                    leading: Icon(Icons.location_on_outlined),
                    title: Text(locations[index]),
                    trailing: Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).pop(locations[index]),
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

class TravelGuestPickerSheet extends StatefulWidget {
  const TravelGuestPickerSheet({
    super.key,
    required this.initialRooms,
    required this.initialGuests,
  });

  final int initialRooms;
  final int initialGuests;

  @override
  State<TravelGuestPickerSheet> createState() => _TravelGuestPickerSheetState();
}

class _TravelGuestPickerSheetState extends State<TravelGuestPickerSheet> {
  late int _rooms = widget.initialRooms;
  late int _guests = widget.initialGuests;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Rooms and guests', style: AppTypography.sectionHeading),
            const SizedBox(height: AppSpacing.md),
            _TravelSearchCounterRow(
              label: 'Rooms',
              value: _rooms,
              minimum: 1,
              maximum: 9,
              onChanged: (value) => setState(() => _rooms = value),
            ),
            _TravelSearchCounterRow(
              label: 'Guests',
              value: _guests,
              minimum: 1,
              maximum: 9,
              onChanged: (value) => setState(() => _guests = value),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop((_rooms, _guests)),
                child: const Text('Apply'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TravelPassengersPickerSheet extends StatefulWidget {
  const TravelPassengersPickerSheet({
    super.key,
    required this.initialPassengers,
  });

  final int initialPassengers;

  @override
  State<TravelPassengersPickerSheet> createState() =>
      _TravelPassengersPickerSheetState();
}

class _TravelPassengersPickerSheetState
    extends State<TravelPassengersPickerSheet> {
  late int _passengers = widget.initialPassengers;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Passengers', style: AppTypography.sectionHeading),
            const SizedBox(height: AppSpacing.md),
            _TravelSearchCounterRow(
              label: 'Passengers',
              value: _passengers,
              minimum: 1,
              maximum: 9,
              onChanged: (value) => setState(() => _passengers = value),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(_passengers),
                child: const Text('Apply'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TravelClassPickerSheet extends StatelessWidget {
  const TravelClassPickerSheet({
    super.key,
    required this.isTrain,
    required this.selected,
  });

  final bool isTrain;
  final String selected;

  @override
  Widget build(BuildContext context) {
    final classes = isTrain
        ? const ['Sleeper', 'AC 3 Tier', 'AC 2 Tier', 'AC First Class']
        : const ['AC Sleeper', 'Non-AC Sleeper', 'AC Seater', 'Non-AC Seater'];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Travel class', style: AppTypography.sectionHeading),
            const SizedBox(height: AppSpacing.sm),
            RadioGroup<String>(
              groupValue: selected,
              onChanged: (value) {
                if (value != null) Navigator.of(context).pop(value);
              },
              child: Column(
                children: classes
                    .map(
                      (travelClass) => RadioListTile<String>(
                        value: travelClass,
                        title: Text(travelClass),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TravelSearchCounterRow extends StatelessWidget {
  const _TravelSearchCounterRow({
    required this.label,
    required this.value,
    required this.minimum,
    required this.onChanged,
    this.maximum = 99,
  });

  final String label;
  final int value;
  final int minimum;
  final int maximum;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        label,
        style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w700),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: value > minimum ? () => onChanged(value - 1) : null,
            icon: Icon(Icons.remove_circle_outline_rounded),
          ),
          Text('$value', style: AppTypography.cardHeading),
          IconButton(
            onPressed: value < maximum ? () => onChanged(value + 1) : null,
            icon: Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
    );
  }
}
