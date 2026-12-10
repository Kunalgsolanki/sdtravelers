import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart' as flutter;
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme/theme.dart';
import '../../../core/utils/app_constants.dart';
import '../../../core/utils/app_helpers.dart';
import '../../../shared/widgets/shared_widgets.dart';
import '../controller/auth_controller.dart';
import '../models/user_model.dart';
import '../widgets/auth_hero_carousel.dart';

enum _AuthStep { phone, otp, register, recover }

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _scrollController = ScrollController();
  final _phoneController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _recoverEmailController = TextEditingController();

  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _otpFocusNodes = List.generate(6, (_) => FocusNode());

  late final AuthController _authController;
  _AuthStep _step = _AuthStep.phone;
  String _countryDialCode = '+91';
  String _fullPhoneNumber = '';
  String _generatedOtp = '';
  int _resendSeconds = 30;
  Timer? _resendTimer;
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<AuthController>()) {
      _authController = Get.find<AuthController>();
    } else {
      AuthBinding().dependencies();
      _authController = Get.find<AuthController>();
    }
  }

  void _setStep(_AuthStep nextStep) {
    setState(() => _step = nextStep);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    _scrollController.dispose();
    _phoneController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _recoverEmailController.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final n in _otpFocusNodes) {
      n.dispose();
    }
    super.dispose();
  }

  String get _enteredOtp => _otpControllers.map((c) => c.text.trim()).join();

  bool get _hasValidPhone {
    final digits = _fullPhoneNumber.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 10 || _phoneController.text.trim().length >= 8;
  }

  void _startOtpCountdown() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 30);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds -= 1);
      }
    });
  }

  void _clearOtpFields() {
    for (final c in _otpControllers) {
      c.clear();
    }
  }

  void _sendOtp({String? overridePhone}) {
    final raw =
        overridePhone ??
        (_fullPhoneNumber.isNotEmpty
            ? _fullPhoneNumber
            : '$_countryDialCode${_phoneController.text.trim()}');
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid 10-digit mobile number')),
      );
      return;
    }

    _clearOtpFields();
    _fullPhoneNumber = raw.startsWith('+') ? raw : '+$raw';
    _generatedOtp = _authController.generateRandomOtp();
    _setStep(_AuthStep.otp);
    _startOtpCountdown();
  }

  void _autoFillOtp() {
    if (_generatedOtp.length != 6) return;
    AppHelpers.hapticSelection();
    for (var i = 0; i < 6; i++) {
      _otpControllers[i].text = _generatedOtp[i];
    }
    setState(() {});
  }

  void _navigateHome() {
    if (Get.key.currentState != null) {
      Get.offAllNamed<void>(AppRoutes.home);
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    }
  }

  Future<void> _verifyOtp() async {
    if (_isBusy) return;
    if (_enteredOtp != _generatedOtp) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid OTP. Tap Auto-fill or check the test code.'),
        ),
      );
      return;
    }

    setState(() => _isBusy = true);
    AuthUser? existing;
    try {
      existing = await _authController.loginExistingUser(_fullPhoneNumber);
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not sign in: $error')));
      return;
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
    if (!mounted) return;

    if (existing != null) {
      _resendTimer?.cancel();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Welcome back, ${existing.firstName}!')),
      );
      _navigateHome();
      return;
    }

    _resendTimer?.cancel();
    _setStep(_AuthStep.register);
  }

  Future<void> _completeRegistration() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim().toLowerCase();
    if (name.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your full name')),
      );
      return;
    }
    if (!email.contains('@') || !email.contains('.')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address')),
      );
      return;
    }

    setState(() => _isBusy = true);
    final user = AuthUser(
      phone: _fullPhoneNumber,
      fullName: name,
      email: email,
    );
    try {
      await _authController.registerAndLogin(user);
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not complete registration: $error')),
      );
      return;
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
    if (!mounted) return;

    _navigateHome();
  }

  Future<void> _recoverAccount() async {
    final email = _recoverEmailController.text.trim().toLowerCase();
    if (!email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your registered email address')),
      );
      return;
    }
    AuthUser? user;
    try {
      user = await _authController.findRegisteredUserByEmail(email);
    } on Object catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not find account: $error')));
      return;
    }
    if (!mounted) return;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No account found with that email. Sign in with OTP.'),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Account found for ${user.phone}. Sending OTP.')),
    );
    _sendOtp(overridePhone: user.phone);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.figmaNavBg,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const AuthHeroCarousel(),
            Obx(() {
              final err = _authController.error.value;
              if (err == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Text(
                  'Session could not be restored: $err',
                  style: AppTypography.caption.copyWith(color: AppColors.error),
                ),
              );
            }),
            Expanded(
              child: Container(
                width: double.infinity,
                color: AppColors.background,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    MediaQuery.viewPaddingOf(context).bottom + AppSpacing.base,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppConstants.maxContentWidth,
                      ),
                      child: Column(
                        children: [
                          PressLiftCard(
                            borderRadius: AppRadius.xlBorder,
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              layoutBuilder: (currentChild, previousChildren) {
                                return Stack(
                                  alignment: Alignment.topCenter,
                                  children: [
                                    ...previousChildren,
                                    ?currentChild,
                                  ],
                                );
                              },
                              child: switch (_step) {
                                _AuthStep.phone => _buildPhoneStep(),
                                _AuthStep.otp => _buildOtpStep(),
                                _AuthStep.register => _buildRegisterStep(),
                                _AuthStep.recover => _buildRecoverStep(),
                              },
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _buildMemberPrivilegesStrip(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoneStep() {
    final canContinue = _hasValidPhone;
    return Column(
      key: const ValueKey('auth-step-phone'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.skyPrimary,
              size: 14,
            ),
            const SizedBox(width: 4),
            Text(
              'Quick 10-Second Login',
              style: AppTypography.caption.copyWith(
                color: AppColors.skyPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Welcome to SD Travelers',
          style: AppTypography.heading2.copyWith(
            color: AppColors.inkNavy,
            fontSize: 21,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Enter your mobile number to receive a secure OTP. No password needed.',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textMuted,
            fontSize: 12.5,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'MOBILE NUMBER',
          style: AppTypography.caption.copyWith(
            color: AppColors.textMuted,
            fontWeight: FontWeight.w700,
            fontSize: 10.5,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        flutter.Theme(
          data: flutter.ThemeData.light().copyWith(
            colorScheme: const flutter.ColorScheme.light(
              primary: AppColors.skyPrimary,
            ),
          ),
          child: flutter.Material(
            color: Colors.white,
            child: IntlPhoneField(
              controller: _phoneController,
              initialCountryCode: 'IN',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              dropdownTextStyle: AppTypography.bodySmall.copyWith(
                color: AppColors.inkNavy,
                fontWeight: FontWeight.w700,
              ),
              style: AppTypography.body.copyWith(color: AppColors.inkNavy),
              cursorColor: AppColors.skyPrimary,
              decoration: flutter.InputDecoration(
                hintText: '98765 43210',
                filled: true,
                fillColor: Colors.white,
                suffixIcon: Icon(
                  Icons.phone_outlined,
                  color: AppColors.textMuted,
                  size: 18,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.base,
                  vertical: AppSpacing.md,
                ),
                border: flutter.OutlineInputBorder(
                  borderRadius: AppRadius.largeBorder,
                  borderSide: flutter.BorderSide(color: AppColors.borderSubtle),
                ),
                enabledBorder: flutter.OutlineInputBorder(
                  borderRadius: AppRadius.largeBorder,
                  borderSide: flutter.BorderSide(color: AppColors.borderSubtle),
                ),
                focusedBorder: flutter.OutlineInputBorder(
                  borderRadius: AppRadius.largeBorder,
                  borderSide: const flutter.BorderSide(
                    color: AppColors.skyPrimary,
                    width: 1.5,
                  ),
                ),
              ),
              onCountryChanged: (country) {
                setState(() => _countryDialCode = '+${country.dialCode}');
              },
              onChanged: (phone) {
                setState(() => _fullPhoneNumber = phone.completeNumber);
              },
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          width: double.infinity,
          child: PressLiftCard(
            key: const ValueKey('continue-with-otp-button'),
            onTap: () => _sendOtp(),
            borderRadius: AppRadius.largeBorder,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                gradient: canContinue ? AppGradients.skyAction : null,
                color: canContinue ? null : const Color(0xFF9ACCE8),
              ),
              alignment: Alignment.center,
              child: Text(
                'Continue with OTP  →',
                style: AppTypography.button.copyWith(
                  color: AppColors.surface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: () => _setStep(_AuthStep.recover),
              child: Text(
                'Forgot / Recover account?',
                style: AppTypography.caption.copyWith(
                  color: AppColors.skyPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.verified_user_outlined,
              size: 13,
              color: AppColors.success,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                'Instant verification · Zero spam · Protected by Privacy Policy',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textMuted,
                  fontSize: 10.5,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOtpStep() {
    final canVerify = _enteredOtp.length == 6 && !_isBusy;
    return Column(
      key: const ValueKey('auth-step-otp'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () {
            _resendTimer?.cancel();
            _setStep(_AuthStep.phone);
          },
          child: Text(
            '< Change number ($_fullPhoneNumber)',
            style: AppTypography.caption.copyWith(
              color: AppColors.skyPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Verify Mobile OTP',
          style: AppTypography.heading2.copyWith(
            color: AppColors.inkNavy,
            fontSize: 21,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'We sent a 6-digit code to $_fullPhoneNumber',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textMuted,
            fontSize: 12.5,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: AppColors.turquoiseTint,
            borderRadius: AppRadius.largeBorder,
            border: Border.all(
              color: AppColors.skyPrimary.withValues(alpha: 0.28),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 15,
                color: AppColors.skyPrimary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Test OTP: $_generatedOtp',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.inkNavy,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ),
              GestureDetector(
                key: const ValueKey('otp-autofill-button'),
                onTap: _autoFillOtp,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.skyPrimary,
                    borderRadius: AppRadius.pillBorder,
                  ),
                  child: Text(
                    'Auto-fill',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.surface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: List.generate(6, (index) {
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index < 5 ? 6 : 0),
                child: TextField(
                  key: ValueKey('otp-box-$index'),
                  controller: _otpControllers[index],
                  focusNode: _otpFocusNodes[index],
                  keyboardType: TextInputType.number,
                  textAlign: TextAlign.center,
                  maxLength: 1,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: AppTypography.heading3.copyWith(
                    color: AppColors.inkNavy,
                    fontSize: 18,
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    filled: true,
                    fillColor: AppColors.surfaceSubtle,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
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
                      borderSide: BorderSide(
                        color: AppColors.skyPrimary,
                        width: 1.6,
                      ),
                    ),
                  ),
                  onChanged: (value) {
                    if (value.isNotEmpty && index < 5) {
                      _otpFocusNodes[index + 1].requestFocus();
                    } else if (value.isEmpty && index > 0) {
                      _otpFocusNodes[index - 1].requestFocus();
                    }
                    setState(() {});
                  },
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _resendSeconds > 0
                  ? Text(
                      'Resend code in ${_resendSeconds}s',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textMuted,
                      ),
                    )
                  : GestureDetector(
                      onTap: () => _sendOtp(overridePhone: _fullPhoneNumber),
                      child: Text(
                        'Resend OTP',
                        style: AppTypography.caption.copyWith(
                          color: AppColors.skyPrimary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
            ),
            PressLiftCard(
              key: const ValueKey('verify-otp-button'),
              onTap: _verifyOtp,
              borderRadius: AppRadius.mediumBorder,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  gradient: canVerify ? AppGradients.skyAction : null,
                  color: canVerify ? null : AppColors.indicatorInactive,
                ),
                child: Text(
                  _isBusy ? 'Verifying...' : 'Verify & Login',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.surface,
                    fontWeight: FontWeight.w800,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRegisterStep() {
    final canComplete =
        _nameController.text.trim().length >= 2 &&
        _emailController.text.trim().contains('@') &&
        !_isBusy;

    return Column(
      key: const ValueKey('auth-step-register'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              color: AppColors.success,
              size: 16,
            ),
            const SizedBox(width: 5),
            Text(
              'Mobile Verified',
              style: AppTypography.caption.copyWith(
                color: AppColors.success,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Complete your profile',
          style: AppTypography.heading2.copyWith(
            color: AppColors.inkNavy,
            fontSize: 21,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Used for ticket issuance, PNR matching & WhatsApp trip updates.',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textMuted,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Full Name (as per Govt. ID)',
          style: AppTypography.caption.copyWith(
            color: AppColors.inkNavy,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          key: const ValueKey('register-name-field'),
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          style: AppTypography.body.copyWith(color: AppColors.inkNavy),
          onChanged: (_) => setState(() {}),
          decoration: _inputDecoration('e.g. Rahul Sharma'),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Email Address (for e-ticket receipt)',
          style: AppTypography.caption.copyWith(
            color: AppColors.inkNavy,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          key: const ValueKey('register-email-field'),
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          textCapitalization: TextCapitalization.none,
          autocorrect: false,
          enableSuggestions: false,
          inputFormatters: const [_LowerCaseTextFormatter()],
          textInputAction: TextInputAction.done,
          style: AppTypography.body.copyWith(color: AppColors.inkNavy),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _completeRegistration(),
          decoration: _inputDecoration('e.g. rahul@example.com'),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          child: PressLiftCard(
            key: const ValueKey('complete-registration-button'),
            onTap: _completeRegistration,
            borderRadius: AppRadius.largeBorder,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                gradient: canComplete ? AppGradients.skyAction : null,
                color: canComplete ? null : const Color(0xFF9ACCE8),
              ),
              alignment: Alignment.center,
              child: Text(
                'Complete & Enter SD Travelers  →',
                style: AppTypography.button.copyWith(
                  color: AppColors.surface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecoverStep() {
    return Column(
      key: const ValueKey('auth-step-recover'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () => _setStep(_AuthStep.phone),
          child: Text(
            '< Back to mobile login',
            style: AppTypography.caption.copyWith(
              color: AppColors.skyPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          'Recover your account',
          style: AppTypography.heading2.copyWith(
            color: AppColors.inkNavy,
            fontSize: 21,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Forgot your registered mobile number? Enter your email to receive a recovery OTP.',
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textMuted,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          key: const ValueKey('recover-email-field'),
          controller: _recoverEmailController,
          keyboardType: TextInputType.emailAddress,
          textCapitalization: TextCapitalization.none,
          autocorrect: false,
          enableSuggestions: false,
          inputFormatters: const [_LowerCaseTextFormatter()],
          textInputAction: TextInputAction.done,
          style: AppTypography.body.copyWith(color: AppColors.inkNavy),
          onSubmitted: (_) => _recoverAccount(),
          decoration: _inputDecoration('e.g. rahul@example.com'),
        ),
        const SizedBox(height: AppSpacing.md),
        SizedBox(
          width: double.infinity,
          child: PressLiftCard(
            key: const ValueKey('recover-send-otp-button'),
            onTap: _recoverAccount,
            borderRadius: AppRadius.largeBorder,
            child: Container(
              height: 48,
              decoration: BoxDecoration(gradient: AppGradients.skyAction),
              alignment: Alignment.center,
              child: Text(
                'Send Recovery OTP  →',
                style: AppTypography.button.copyWith(
                  color: AppColors.surface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.surfaceSubtle,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: AppRadius.largeBorder,
        borderSide: BorderSide(color: AppColors.borderSubtle),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.largeBorder,
        borderSide: BorderSide(color: AppColors.borderSubtle),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadius.largeBorder,
        borderSide: BorderSide(color: AppColors.skyPrimary, width: 1.5),
      ),
    );
  }

  Widget _buildMemberPrivilegesStrip() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.figmaNavBg,
        borderRadius: AppRadius.xlBorder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF473E26),
              borderRadius: AppRadius.pillBorder,
            ),
            child: Text(
              '✨ Member Privileges',
              style: AppTypography.caption.copyWith(
                color: const Color(0xFFFACC15),
                fontWeight: FontWeight.w700,
                fontSize: 10.5,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Unlock exclusive travel fares & instant tickets.',
            style: AppTypography.cardHeading.copyWith(
              color: AppColors.surface,
              fontSize: 14.5,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '• ₹500 Welcome Voucher on your first booking\n'
            '• Instant WhatsApp E-Tickets with live PNR\n'
            '• 256-Bit Bank Grade SSL Encryption',
            style: AppTypography.caption.copyWith(
              color: AppColors.surface.withValues(alpha: 0.78),
              fontSize: 11,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _LowerCaseTextFormatter extends TextInputFormatter {
  const _LowerCaseTextFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final lower = newValue.text.toLowerCase();
    if (lower == newValue.text) return newValue;
    final baseOffset = newValue.selection.baseOffset.clamp(0, lower.length);
    final extentOffset = newValue.selection.extentOffset.clamp(0, lower.length);
    return TextEditingValue(
      text: lower,
      selection: TextSelection(
        baseOffset: baseOffset,
        extentOffset: extentOffset,
        affinity: newValue.selection.affinity,
        isDirectional: newValue.selection.isDirectional,
      ),
    );
  }
}
