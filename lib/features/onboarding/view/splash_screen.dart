import 'dart:async';
import 'dart:math' as math;

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_gradients.dart';
import '../../../theme/app_radius.dart';
import '../../../theme/app_spacing.dart';
import '../../../theme/app_typography.dart';
import '../../../utils/constants.dart';
import '../../auth/controller/auth_controller.dart';
import '../controller/onboarding_controller.dart';
import '../controller/splash_controller.dart';

class _AnimatedAirplane extends StatelessWidget {
  const _AnimatedAirplane({required this.animation});

  final Animation<double> animation;

  static const _planeSize = 38.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final left = _planeSize / 2 + 8;
        final right = size.width - _planeSize / 2 - 8;
        final path = Path()
          ..moveTo(left, size.height * 0.82)
          ..cubicTo(
            size.width * 0.3,
            size.height * 0.12,
            size.width * 0.68,
            size.height * 0.04,
            right,
            size.height * 0.36,
          );
        final metric = path.computeMetrics().first;

        return AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final progress = Curves.easeInOutCubic.transform(animation.value);
            final distance = (progress * metric.length)
                .clamp(0.0, metric.length - 0.001)
                .toDouble();
            final tangent = metric.getTangentForOffset(distance)!;

            return CustomPaint(
              key: const ValueKey('splash-flight-path'),
              size: size,
              painter: _FlightArcPainter(path: path),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: tangent.position.dx - _planeSize / 2,
                    top: tangent.position.dy - _planeSize / 2,
                    child: Transform.rotate(
                      angle: tangent.angle + math.pi / 2,
                      child: Container(
                        key: const ValueKey('splash-airplane'),
                        width: _planeSize,
                        height: _planeSize,
                        decoration: BoxDecoration(
                          color: AppColors.heroNavy.withValues(alpha: 0.78),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.heroNavy.withValues(alpha: 0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.flight_rounded,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _FlightArcPainter extends CustomPainter {
  const _FlightArcPainter({required this.path});

  final Path path;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FlightArcPainter oldDelegate) =>
      oldDelegate.path != path;
}

class _IntroCategoryChip extends StatelessWidget {
  const _IntroCategoryChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.primaryOrange),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: Colors.white.withValues(alpha: 0.94),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashWelcomeCard extends StatelessWidget {
  const _SplashWelcomeCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.heroNavy.withValues(alpha: 0.82),
        borderRadius: AppRadius.xlBorder,
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: AppColors.heroNavy.withValues(alpha: 0.25),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.primaryOrange.withValues(alpha: 0.13),
              borderRadius: AppRadius.pillBorder,
            ),
            child: Text(
              AppConstants.splashCompanyLabel,
              style: AppTypography.label.copyWith(
                color: AppColors.primaryOrange,
                letterSpacing: 0.9,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            AppConstants.appName,
            textAlign: TextAlign.center,
            style: AppTypography.heading1.copyWith(
              color: Colors.white,
              fontSize: 26,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            AppConstants.splashTagline,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(
              color: Colors.white.withValues(alpha: 0.8),
              height: 1.45,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: const [
              _IntroCategoryChip(icon: Icons.flight_rounded, label: 'Flights'),
              _IntroCategoryChip(
                icon: Icons.apartment_rounded,
                label: 'Hotels & Resorts',
              ),
              _IntroCategoryChip(
                icon: Icons.explore_rounded,
                label: 'Tour Packages',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SkipIntroButton extends StatelessWidget {
  const _SkipIntroButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.heroNavy.withValues(alpha: 0.72),
      borderRadius: AppRadius.pillBorder,
      child: InkWell(
        onTap: onPressed,
        borderRadius: AppRadius.pillBorder,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadius.pillBorder,
            border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Skip Intro',
                style: AppTypography.caption.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(Icons.arrow_forward_rounded, size: 14, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.controller});

  final SplashGetxController? controller;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final SplashGetxController _controller;
  late final AnimationController _flightAnimation;
  final Completer<void> _skipMinimumDisplay = Completer<void>();
  Completer<void>? _flightSequenceCompletion;
  AnimationStatusListener? _flightStatusListener;
  bool _hasStartupError = false;

  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<SplashGetxController>()) {
      SplashBinding().dependencies();
    }
    _controller = widget.controller ?? Get.find<SplashGetxController>();
    _flightAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) => _startBoot());
  }

  Future<void> _startBoot() async {
    if (!mounted) return;
    try {
      final routeFuture = _controller.initializeAndResolveRoute(
        context,
        onboardingController: Get.find<OnboardingGetxController>(),
        authController: Get.find<AuthController>(),
        skipMinimumDisplay: _skipMinimumDisplay.future,
      );
      final flightSequence = _playFlightSequence();
      final nextRoute = await routeFuture;
      await flightSequence;
      if (!mounted) return;
      await Navigator.of(context).pushReplacementNamed(nextRoute);
    } on Object catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stackTrace),
      );
      _completeFlightSequence();
      if (!mounted) return;
      setState(() => _hasStartupError = true);
    }
  }

  void _retryStartup() {
    setState(() => _hasStartupError = false);
    _startBoot();
  }

  Future<void> _playFlightSequence() {
    if (_skipMinimumDisplay.isCompleted) return Future<void>.value();

    final completion = Completer<void>();
    _flightSequenceCompletion = completion;
    late final AnimationStatusListener listener;
    listener = (status) {
      if (status == AnimationStatus.completed) {
        _completeFlightSequence();
      }
    };
    _flightStatusListener = listener;
    _flightAnimation.addStatusListener(listener);
    _skipMinimumDisplay.future.then((_) => _completeFlightSequence());
    _flightAnimation.forward();
    return completion.future;
  }

  void _completeFlightSequence() {
    final listener = _flightStatusListener;
    if (listener != null) {
      _flightAnimation.removeStatusListener(listener);
      _flightStatusListener = null;
    }
    if (_flightAnimation.isAnimating) _flightAnimation.stop();

    final completion = _flightSequenceCompletion;
    _flightSequenceCompletion = null;
    if (completion != null && !completion.isCompleted) {
      completion.complete();
    }
  }

  void _skipIntro() {
    if (!_skipMinimumDisplay.isCompleted) {
      _skipMinimumDisplay.complete();
    }
    _completeFlightSequence();
  }

  @override
  void dispose() {
    if (!_skipMinimumDisplay.isCompleted) {
      _skipMinimumDisplay.complete();
    }
    _completeFlightSequence();
    _flightAnimation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.heroNavy,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppConstants.splashBackgroundImage,
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          ColoredBox(color: AppColors.heroNavy.withValues(alpha: 0.34)),
          DecoratedBox(
            decoration: BoxDecoration(gradient: AppGradients.heroBottomOverlay),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    Positioned(
                      top: AppSpacing.sm,
                      right: AppSpacing.md,
                      child: _SkipIntroButton(onPressed: _skipIntro),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      top: constraints.maxHeight * 0.25,
                      height: constraints.maxHeight * 0.09,
                      child: IgnorePointer(
                        child: _AnimatedAirplane(animation: _flightAnimation),
                      ),
                    ),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 380),
                          child: const _SplashWelcomeCard(),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          if (_hasStartupError)
            Positioned.fill(
              child: ColoredBox(
                color: AppColors.heroNavy.withValues(alpha: 0.96),
                child: SafeArea(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.cloud_off_rounded,
                            color: Colors.white,
                            size: 36,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Could not restore your session',
                            textAlign: TextAlign.center,
                            style: AppTypography.heading3.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Please try again to load your saved account.',
                            textAlign: TextAlign.center,
                            style: AppTypography.bodySmall.copyWith(
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          TextButton(
                            onPressed: _retryStartup,
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.skyBright,
                            ),
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
