import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_toast.dart';
import '../providers/auth_provider.dart';

/// OTP code entry + resend timer — FLUTTER_APP_SPEC.md §6 (Authentication).
class OtpVerifyScreen extends StatefulWidget {
  const OtpVerifyScreen({super.key, required this.phone});

  final String phone;

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  final _otpController = TextEditingController();
  Timer? _timer;
  int _secondsLeft = 30;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _secondsLeft = 30;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verify(AuthProvider auth) async {
    final otp = _otpController.text.trim();
    if (otp.isEmpty) {
      AppToast.error(context, 'Enter the OTP code');
      return;
    }
    final ok = await auth.verifyOtp(widget.phone, otp);
    if (!mounted) return;
    if (!ok) {
      AppToast.error(context, auth.errorMessage ?? 'Invalid or expired OTP');
      return;
    }
    if (auth.lastOtpWasNewUser) {
      AppToast.show(context, 'No account found — please sign up to continue');
      context.go('/auth?signup=true');
    } else {
      context.go('/home');
    }
  }

  Future<void> _resend(AuthProvider auth) async {
    final ok = await auth.resendOtp(widget.phone);
    if (!mounted) return;
    if (ok) {
      _startTimer();
      AppToast.success(context, 'OTP resent');
    } else {
      AppToast.error(context, auth.errorMessage ?? 'Could not resend OTP');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Verify OTP')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Enter the code sent to', style: AppTextStyles.bodyMedium()),
            Text(widget.phone, style: AppTextStyles.h2()),
            const SizedBox(height: AppSpacing.xxl),
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              maxLength: 6,
              style: AppTextStyles.h1(),
              decoration: InputDecoration(
                counterText: '',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(label: 'Verify', isLoading: auth.isBusy, onPressed: () => _verify(auth)),
            const SizedBox(height: AppSpacing.lg),
            Center(
              child: _secondsLeft > 0
                  ? Text('Resend OTP in ${_secondsLeft}s', style: AppTextStyles.bodyMedium())
                  : TextButton(
                      onPressed: () => _resend(auth),
                      child: Text('Resend OTP', style: AppTextStyles.bodyMedium(color: AppColors.primary)),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
