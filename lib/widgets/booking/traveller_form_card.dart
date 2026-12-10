import 'package:material_ui/material_ui.dart';

import '../../models/flight_booking_models.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// Form card for a single traveller in the traveller details step.
class TravellerFormCard extends StatefulWidget {
  const TravellerFormCard({
    super.key,
    required this.index,
    required this.details,
    required this.isInternational,
    required this.onChanged,
    this.onRemove,
  });

  final int index;
  final TravellerDetails details;
  final bool isInternational;
  final ValueChanged<TravellerDetails> onChanged;
  final VoidCallback? onRemove;

  @override
  State<TravellerFormCard> createState() => _TravellerFormCardState();
}

class _TravellerFormCardState extends State<TravellerFormCard> {
  late final TextEditingController _firstCtrl;
  late final TextEditingController _lastCtrl;
  late final TextEditingController _dobCtrl;
  late final TextEditingController _idCtrl;
  late String _gender;
  late String _nationality;
  late String _idType;

  static const _genders = ['Male', 'Female', 'Other'];
  static const _nationalities = [
    'Indian',
    'American',
    'British',
    'Canadian',
    'Other',
  ];
  static const _domesticIds = ['Aadhaar / PAN', 'Voter ID', 'Driving License'];
  static const _intlIds = ['Passport'];

  @override
  void initState() {
    super.initState();
    _firstCtrl = TextEditingController(text: widget.details.firstName);
    _lastCtrl = TextEditingController(text: widget.details.lastName);
    _dobCtrl = TextEditingController(text: widget.details.dateOfBirth);
    _idCtrl = TextEditingController(text: widget.details.idNumber);
    _gender = widget.details.gender;
    _nationality = widget.details.nationality;
    _idType = widget.details.idType;
  }

  @override
  void dispose() {
    _firstCtrl.dispose();
    _lastCtrl.dispose();
    _dobCtrl.dispose();
    _idCtrl.dispose();
    super.dispose();
  }

  void _emit() {
    widget.onChanged(
      TravellerDetails(
        firstName: _firstCtrl.text.trim(),
        lastName: _lastCtrl.text.trim(),
        dateOfBirth: _dobCtrl.text.trim(),
        gender: _gender,
        nationality: _nationality,
        idType: _idType,
        idNumber: _idCtrl.text.trim(),
      ),
    );
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.subtract(const Duration(days: 365 * 25)),
      firstDate: DateTime(1930),
      lastDate: now,
    );
    if (picked != null) {
      _dobCtrl.text =
          '${picked.day.toString().padLeft(2, '0')}/'
          '${picked.month.toString().padLeft(2, '0')}/'
          '${picked.year}';
      _emit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final idOptions = widget.isInternational ? _intlIds : _domesticIds;
    if (!idOptions.contains(_idType)) _idType = idOptions.first;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.xlBorder,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: AppColors.figmaSkyTint,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Text(
                  'ADULT ${widget.index + 1}  ·  12+ years',
                  style: AppTypography.label.copyWith(
                    color: AppColors.skyPrimary,
                  ),
                ),
                const Spacer(),
                if (widget.onRemove != null)
                  GestureDetector(
                    onTap: widget.onRemove,
                    child: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _Field(
                        label: 'First Name',
                        controller: _firstCtrl,
                        onChanged: (_) => _emit(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _Field(
                        label: 'Last Name',
                        controller: _lastCtrl,
                        onChanged: (_) => _emit(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: _pickDob,
                        child: AbsorbPointer(
                          child: _Field(
                            label: 'Date of Birth',
                            controller: _dobCtrl,
                            suffix: Icon(
                              Icons.calendar_month_outlined,
                              size: 18,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _DropdownField<String>(
                        label: 'Gender',
                        value: _gender,
                        items: _genders,
                        onChanged: (v) {
                          setState(() => _gender = v ?? _gender);
                          _emit();
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                _DropdownField<String>(
                  label: 'Nationality',
                  value: _nationality,
                  items: _nationalities,
                  onChanged: (v) {
                    setState(() => _nationality = v ?? _nationality);
                    _emit();
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                _DropdownField<String>(
                  label: 'ID Type',
                  value: _idType,
                  items: idOptions,
                  onChanged: (v) {
                    setState(() => _idType = v ?? _idType);
                    _emit();
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                _Field(
                  label: widget.isInternational
                      ? 'Passport Number'
                      : 'ID Number',
                  controller: _idCtrl,
                  onChanged: (_) => _emit(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    this.onChanged,
    this.suffix,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: AppColors.textMuted,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          onChanged: onChanged,
          style: AppTypography.body.copyWith(color: AppColors.inkNavy),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            filled: true,
            fillColor: AppColors.surfaceSubtle,
            border: OutlineInputBorder(
              borderRadius: AppRadius.mediumBorder,
              borderSide: BorderSide(color: AppColors.borderSubtle),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.mediumBorder,
              borderSide: BorderSide(color: AppColors.borderSubtle),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppRadius.mediumBorder,
              borderSide: BorderSide(color: AppColors.skyPrimary),
            ),
            suffixIcon: suffix,
          ),
        ),
      ],
    );
  }
}

class _DropdownField<T> extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<T> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: AppColors.textMuted,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          isDense: true,
          style: AppTypography.body.copyWith(color: AppColors.inkNavy),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            filled: true,
            fillColor: AppColors.surfaceSubtle,
            border: OutlineInputBorder(
              borderRadius: AppRadius.mediumBorder,
              borderSide: BorderSide(color: AppColors.borderSubtle),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.mediumBorder,
              borderSide: BorderSide(color: AppColors.borderSubtle),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: AppRadius.mediumBorder,
              borderSide: BorderSide(color: AppColors.skyPrimary),
            ),
          ),
          items: items
              .map(
                (item) => DropdownMenuItem<T>(
                  value: item,
                  child: Text(item.toString()),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
