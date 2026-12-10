import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_typography.dart';

/// Step-progress indicator shown across all booking flow screens.
class BookingStepper extends StatelessWidget {
  const BookingStepper({super.key, required this.currentStep});

  /// 0 = Review, 1 = Travellers, 2 = Add-ons, 3 = Payment
  final int currentStep;

  static const _labels = ['Review', 'Travellers', 'Add-ons', 'Payment'];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.heroNavy,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      child: Row(
        children: List.generate(_labels.length * 2 - 1, (i) {
          if (i.isOdd) return _connector(i ~/ 2);
          final step = i ~/ 2;
          return _StepDot(
            index: step,
            label: _labels[step],
            state: step < currentStep
                ? _StepState.done
                : step == currentStep
                ? _StepState.active
                : _StepState.pending,
          );
        }),
      ),
    );
  }

  Widget _connector(int afterStep) {
    final done = afterStep < currentStep;
    return Expanded(
      child: Container(
        height: 2,
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          gradient: done
              ? const LinearGradient(
                  colors: [AppColors.skyPrimary, AppColors.skyBright],
                )
              : null,
          color: done ? null : AppColors.slateDark,
        ),
      ),
    );
  }
}

enum _StepState { done, active, pending }

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.index,
    required this.label,
    required this.state,
  });

  final int index;
  final String label;
  final _StepState state;

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color borderColor;
    final Widget child;

    switch (state) {
      case _StepState.done:
        bg = AppColors.skyPrimary;
        borderColor = AppColors.skyPrimary;
        child = Icon(Icons.check_rounded, size: 12, color: Colors.white);
      case _StepState.active:
        bg = AppColors.skyBright;
        borderColor = AppColors.skyBright;
        child = Text(
          '${index + 1}',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        );
      case _StepState.pending:
        bg = AppColors.slateDark;
        borderColor = AppColors.slateDark;
        child = Text(
          '${index + 1}',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted,
          ),
        );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor, width: 1.5),
          ),
          alignment: Alignment.center,
          child: child,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: state == _StepState.pending
                ? AppColors.textMuted
                : Colors.white,
            fontSize: 10,
            fontWeight: state == _StepState.active
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
