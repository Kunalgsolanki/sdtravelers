import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/flight_search_data.dart';
import '../../features/flights/controller/flight_search_controller.dart';
import '../../models/flight_search_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

class FlightTripTypeSelector extends StatelessWidget {
  const FlightTripTypeSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final FlightTripType selected;
  final ValueChanged<FlightTripType> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: FlightTripType.values.map((type) {
        final isSelected = selected == type;
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: Material(
              color: isSelected
                  ? AppColors.primaryTurquoise.withValues(alpha: 0.24)
                  : AppColors.surface,
              borderRadius: AppRadius.mediumBorder,
              child: InkWell(
                onTap: () => onSelected(type),
                borderRadius: AppRadius.mediumBorder,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.sm,
                    horizontal: AppSpacing.xs,
                  ),
                  child: Text(
                    type.label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    style: AppTypography.caption.copyWith(
                      fontSize: 10,
                      color: AppColors.darkNavy,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class FlightAirportField extends StatelessWidget {
  const FlightAirportField({
    super.key,
    required this.label,
    required this.city,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final FlightCity city;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.largeBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.largeBorder,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTypography.caption.copyWith(fontSize: 9)),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      city.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.darkNavy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(icon, size: 16, color: AppColors.deepTurquoise),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FlightDetailField extends StatelessWidget {
  const FlightDetailField({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.largeBorder,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.largeBorder,
        child: SizedBox(
          height: 70,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: AppTypography.caption.copyWith(fontSize: 9)),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall.copyWith(
                          color: value.startsWith('+')
                              ? AppColors.deepTurquoise
                              : AppColors.darkNavy,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Icon(icon, size: 16, color: AppColors.deepTurquoise),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FlightOptionTile extends StatelessWidget {
  const FlightOptionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
    this.tinted = false,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: tinted ? AppColors.turquoiseTint : AppColors.surface,
      borderRadius: AppRadius.largeBorder,
      child: InkWell(
        onTap: () => onChanged(!value),
        borderRadius: AppRadius.largeBorder,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: AppColors.deepTurquoise),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.darkNavy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption.copyWith(fontSize: 9),
                    ),
                  ],
                ),
              ),
              Checkbox(
                value: value,
                onChanged: (updated) => onChanged(updated ?? false),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FlightCityPickerSheet extends StatefulWidget {
  const FlightCityPickerSheet({super.key});

  @override
  State<FlightCityPickerSheet> createState() => _FlightCityPickerSheetState();
}

class _FlightCityPickerSheetState extends State<FlightCityPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final allCities = Get.isRegistered<FlightSearchController>()
        ? Get.find<FlightSearchController>().cities
        : FlightSearchData.cities;
    final cities = allCities.where((city) {
      final query = _query.toLowerCase();
      return city.name.toLowerCase().contains(query) ||
          city.code.toLowerCase().contains(query) ||
          city.state.toLowerCase().contains(query);
    }).toList();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              autofocus: true,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search_rounded),
                hintText: 'Search city or airport',
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: cities.length,
                itemBuilder: (context, index) {
                  final city = cities[index];
                  return ListTile(
                    key: ValueKey('flight-city-${city.code}'),
                    leading: Icon(
                      Icons.location_on_outlined,
                      color: AppColors.deepTurquoise,
                    ),
                    title: Text(city.name),
                    subtitle: Text('${city.airport} · ${city.code}'),
                    onTap: () => Navigator.of(context).pop(city),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FlightTravellerPickerSheet extends StatefulWidget {
  const FlightTravellerPickerSheet({
    super.key,
    required this.initialCount,
    required this.initialCabinClass,
  });

  final int initialCount;
  final FlightCabinClass initialCabinClass;

  @override
  State<FlightTravellerPickerSheet> createState() =>
      _FlightTravellerPickerSheetState();
}

class _FlightTravellerPickerSheetState
    extends State<FlightTravellerPickerSheet> {
  late int _passengers = widget.initialCount;
  late FlightCabinClass _cabinClass = widget.initialCabinClass;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Travellers & cabin', style: AppTypography.heading3),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                const Expanded(child: Text('Adults')),
                IconButton(
                  onPressed: _passengers <= 1
                      ? null
                      : () => setState(() => _passengers--),
                  icon: Icon(Icons.remove_circle_outline),
                ),
                Text('$_passengers'),
                IconButton(
                  onPressed: _passengers >= 9
                      ? null
                      : () => setState(() => _passengers++),
                  icon: Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('Cabin class', style: AppTypography.bodySmall),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: FlightCabinClass.values.map((cabin) {
                return ChoiceChip(
                  label: Text(cabin.label),
                  selected: _cabinClass == cabin,
                  onSelected: (_) => setState(() => _cabinClass = cabin),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () =>
                    Navigator.of(context).pop((_passengers, _cabinClass)),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
