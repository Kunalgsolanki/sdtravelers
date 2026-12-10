import 'package:material_ui/material_ui.dart';

import '../../models/flight_search_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_gradients.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

enum FlightSortOption { cheapest, fastest }

enum FlightStopFilter { all, nonStop, oneStop }

enum FlightDepartureWindow { anyTime, before6Am, morning, afternoon, after6Pm }

/// Immutable filter state for flight search results.
class FlightFilterState {
  const FlightFilterState({
    this.stops = FlightStopFilter.all,
    this.departureWindow = FlightDepartureWindow.anyTime,
    this.airlines = const <String>{},
  });

  final FlightStopFilter stops;
  final FlightDepartureWindow departureWindow;
  final Set<String> airlines;

  int get activeCount =>
      (stops != FlightStopFilter.all ? 1 : 0) +
      (departureWindow != FlightDepartureWindow.anyTime ? 1 : 0) +
      airlines.length;

  FlightFilterState copyWith({
    FlightStopFilter? stops,
    FlightDepartureWindow? departureWindow,
    Set<String>? airlines,
  }) {
    return FlightFilterState(
      stops: stops ?? this.stops,
      departureWindow: departureWindow ?? this.departureWindow,
      airlines: airlines ?? this.airlines,
    );
  }

  bool matches(FlightOffer flight) {
    switch (stops) {
      case FlightStopFilter.all:
        break;
      case FlightStopFilter.nonStop:
        if (flight.stops != 0) return false;
      case FlightStopFilter.oneStop:
        if (flight.stops == 0) return false;
    }

    if (!matchesDepartureWindow(flight.departureTime, departureWindow)) {
      return false;
    }

    if (airlines.isNotEmpty && !airlines.contains(flight.airline)) {
      return false;
    }

    return true;
  }

  static bool matchesDepartureWindow(
    String departureTime,
    FlightDepartureWindow window,
  ) {
    if (window == FlightDepartureWindow.anyTime) return true;
    final parts = departureTime.split(':');
    final hour = int.tryParse(parts.first) ?? 0;
    return switch (window) {
      FlightDepartureWindow.anyTime => true,
      FlightDepartureWindow.before6Am => hour < 6,
      FlightDepartureWindow.morning => hour >= 6 && hour < 12,
      FlightDepartureWindow.afternoon => hour >= 12 && hour < 18,
      FlightDepartureWindow.after6Pm => hour >= 18,
    };
  }
}

/// Quick sort and filter chip bar for flight results.
class FlightSortBar extends StatelessWidget {
  const FlightSortBar({
    super.key,
    required this.selected,
    required this.nonStopOnly,
    required this.activeFilterCount,
    required this.onSortChanged,
    required this.onNonStopChanged,
    required this.onFilterTap,
  });

  final FlightSortOption selected;
  final bool nonStopOnly;
  final int activeFilterCount;
  final ValueChanged<FlightSortOption> onSortChanged;
  final ValueChanged<bool> onNonStopChanged;
  final VoidCallback onFilterTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      child: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ChoiceChip(
            label: const Text('Cheapest'),
            selected: selected == FlightSortOption.cheapest,
            onSelected: (_) => onSortChanged(FlightSortOption.cheapest),
            visualDensity: VisualDensity.compact,
          ),
          ChoiceChip(
            label: const Text('Fastest'),
            selected: selected == FlightSortOption.fastest,
            onSelected: (_) => onSortChanged(FlightSortOption.fastest),
            visualDensity: VisualDensity.compact,
          ),
          FilterChip(
            label: const Text('Non-stop'),
            selected: nonStopOnly,
            onSelected: onNonStopChanged,
            visualDensity: VisualDensity.compact,
          ),
          ActionChip(
            key: const ValueKey('refine-flights-chip'),
            avatar: Icon(Icons.tune_rounded, size: 16),
            label: Text(
              activeFilterCount > 0 ? 'Refine ($activeFilterCount)' : 'Refine',
            ),
            onPressed: onFilterTap,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

/// Modal bottom sheet matching the SD Travelers website `REFINE FLIGHTS` panel.
class FlightRefineSheet extends StatefulWidget {
  const FlightRefineSheet({
    super.key,
    required this.initialFilters,
    required this.routeFlights,
  });

  final FlightFilterState initialFilters;
  final List<FlightOffer> routeFlights;

  @override
  State<FlightRefineSheet> createState() => _FlightRefineSheetState();
}

class _FlightRefineSheetState extends State<FlightRefineSheet> {
  late FlightFilterState _draft = widget.initialFilters;

  int get _matchingCount => widget.routeFlights.where(_draft.matches).length;

  @override
  Widget build(BuildContext context) {
    final totalCount = widget.routeFlights.length;
    final nonStopCount = widget.routeFlights.where((f) => f.stops == 0).length;
    final oneStopCount = widget.routeFlights.where((f) => f.stops > 0).length;

    final airlineCounts = <String, int>{};
    for (final flight in widget.routeFlights) {
      airlineCounts.update(flight.airline, (v) => v + 1, ifAbsent: () => 1);
    }

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.52,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Material(
          color: AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              // ── Dark Navy Header ───────────────────────────────────────
              Container(
                color: AppColors.heroNavy,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                ),
                child: Row(
                  children: [
                    Text(
                      'REFINE FLIGHTS',
                      style: AppTypography.label.copyWith(
                        color: Colors.white,
                        fontSize: 13,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const Spacer(),
                    if (_draft.activeCount > 0)
                      TextButton(
                        onPressed: () =>
                            setState(() => _draft = const FlightFilterState()),
                        child: Text(
                          'Reset',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.skyBright,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
              // ── Scrollable Filter Sections ─────────────────────────────
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    const _FilterSectionLabel('STOPS'),
                    const SizedBox(height: AppSpacing.xs),
                    _StopOptionRow(
                      label: 'All Flights',
                      count: totalCount,
                      selected: _draft.stops == FlightStopFilter.all,
                      onTap: () => setState(
                        () => _draft = _draft.copyWith(
                          stops: FlightStopFilter.all,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _StopOptionRow(
                      label: 'Non Stop',
                      count: nonStopCount,
                      selected: _draft.stops == FlightStopFilter.nonStop,
                      onTap: () => setState(
                        () => _draft = _draft.copyWith(
                          stops: FlightStopFilter.nonStop,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    _StopOptionRow(
                      label: '1 Stop',
                      count: oneStopCount,
                      selected: _draft.stops == FlightStopFilter.oneStop,
                      onTap: () => setState(
                        () => _draft = _draft.copyWith(
                          stops: FlightStopFilter.oneStop,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Divider(color: AppColors.borderSubtle),
                    const SizedBox(height: AppSpacing.sm),
                    const _FilterSectionLabel('DEPARTURE TIME'),
                    const SizedBox(height: AppSpacing.sm),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 2.35,
                      children: [
                        _DepartureTile(
                          icon: Icons.schedule_rounded,
                          label: 'Any Time',
                          selected:
                              _draft.departureWindow ==
                              FlightDepartureWindow.anyTime,
                          onTap: () => setState(
                            () => _draft = _draft.copyWith(
                              departureWindow: FlightDepartureWindow.anyTime,
                            ),
                          ),
                        ),
                        _DepartureTile(
                          icon: Icons.wb_twilight_rounded,
                          label: 'Before 6 AM',
                          selected:
                              _draft.departureWindow ==
                              FlightDepartureWindow.before6Am,
                          onTap: () => setState(
                            () => _draft = _draft.copyWith(
                              departureWindow: FlightDepartureWindow.before6Am,
                            ),
                          ),
                        ),
                        _DepartureTile(
                          icon: Icons.wb_sunny_rounded,
                          label: '6 AM - 12 PM',
                          selected:
                              _draft.departureWindow ==
                              FlightDepartureWindow.morning,
                          onTap: () => setState(
                            () => _draft = _draft.copyWith(
                              departureWindow: FlightDepartureWindow.morning,
                            ),
                          ),
                        ),
                        _DepartureTile(
                          icon: Icons.light_mode_outlined,
                          label: '12 PM - 6 PM',
                          selected:
                              _draft.departureWindow ==
                              FlightDepartureWindow.afternoon,
                          onTap: () => setState(
                            () => _draft = _draft.copyWith(
                              departureWindow: FlightDepartureWindow.afternoon,
                            ),
                          ),
                        ),
                        _DepartureTile(
                          icon: Icons.nights_stay_rounded,
                          label: 'After 6 PM',
                          selected:
                              _draft.departureWindow ==
                              FlightDepartureWindow.after6Pm,
                          onTap: () => setState(
                            () => _draft = _draft.copyWith(
                              departureWindow: FlightDepartureWindow.after6Pm,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Divider(color: AppColors.borderSubtle),
                    const SizedBox(height: AppSpacing.sm),
                    const _FilterSectionLabel('AIRLINES'),
                    const SizedBox(height: AppSpacing.xs),
                    ...airlineCounts.entries.map((entry) {
                      final airline = entry.key;
                      final count = entry.value;
                      final checked = _draft.airlines.contains(airline);
                      return CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: AppColors.skyPrimary,
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                airline,
                                style: AppTypography.body.copyWith(
                                  color: AppColors.inkNavy,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '($count)',
                              style: AppTypography.caption.copyWith(
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        value: checked,
                        onChanged: (value) {
                          final next = Set<String>.from(_draft.airlines);
                          if (value == true) {
                            next.add(airline);
                          } else {
                            next.remove(airline);
                          }
                          setState(
                            () => _draft = _draft.copyWith(airlines: next),
                          );
                        },
                      );
                    }),
                  ],
                ),
              ),
              // ── Apply Button ───────────────────────────────────────────
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.xs,
                    AppSpacing.md,
                    AppSpacing.md,
                  ),
                  child: GestureDetector(
                    key: const ValueKey('apply-refine-flights-button'),
                    onTap: () => Navigator.of(context).pop(_draft),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: AppGradients.skyAction,
                        borderRadius: AppRadius.largeBorder,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Show $_matchingCount flights',
                        style: AppTypography.button.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterSectionLabel extends StatelessWidget {
  const _FilterSectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.label.copyWith(
        color: AppColors.textMuted,
        fontSize: 11,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _StopOptionRow extends StatelessWidget {
  const _StopOptionRow({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          gradient: selected ? AppGradients.skyAction : null,
          color: selected ? null : AppColors.surface,
          borderRadius: AppRadius.largeBorder,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTypography.body.copyWith(
                  color: selected ? Colors.white : AppColors.inkNavy,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
            Text(
              '($count)',
              style: AppTypography.caption.copyWith(
                color: selected
                    ? Colors.white.withValues(alpha: 0.9)
                    : AppColors.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DepartureTile extends StatelessWidget {
  const _DepartureTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          gradient: selected ? AppGradients.skyAction : null,
          color: selected ? null : AppColors.surface,
          borderRadius: AppRadius.largeBorder,
          border: Border.all(
            color: selected ? Colors.transparent : AppColors.borderSubtle,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? Colors.white : AppColors.primaryOrange,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption.copyWith(
                color: selected ? Colors.white : AppColors.inkNavy,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
