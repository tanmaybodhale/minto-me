import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_toast.dart';
import '../providers/auth_provider.dart';
import 'google_sign_in_button.dart';
import 'labeled_text_field.dart';

/// Sign In tab body — password login with an "Use OTP instead" toggle on
/// the same screen (per the project owner's explicit decision — OTP is a
/// fallback alongside password, not a replacement). See
/// FLUTTER_APP_SPEC.md §6 (Authentication) and UI Images/07_signin.png.
class LoginForm extends StatefulWidget {
  const LoginForm({super.key, required this.onSwitchToSignUp});

  final VoidCallback onSwitchToSignUp;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _passwordController = TextEditingController();
  final _otpPhoneController = TextEditingController();
  bool _useOtp = false;

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    _otpPhoneController.dispose();
    super.dispose();
  }

  Future<void> _submitPassword(AuthProvider auth) async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await auth.login(id: _idController.text.trim(), password: _passwordController.text);
    if (!mounted) return;
    if (ok) {
      context.go('/home');
    } else {
      AppToast.error(context, auth.errorMessage ?? 'Login failed');
    }
  }

  Future<void> _submitSendOtp(AuthProvider auth) async {
    final phone = _otpPhoneController.text.trim();
    final error = Validators.phone(phone);
    if (error != null) {
      AppToast.error(context, error);
      return;
    }
    final ok = await auth.sendOtp(phone);
    if (!mounted) return;
    if (ok) {
      context.push('/auth/otp-verify', extra: phone);
    } else {
      AppToast.error(context, auth.errorMessage ?? 'Could not send OTP');
    }
  }

  Future<void> _google(AuthProvider auth) async {
    final ok = await auth.signInWithGoogle();
    if (!mounted) return;
    if (!ok) {
      AppToast.error(context, auth.errorMessage ?? 'Google Sign-In failed');
      return;
    }
    if (auth.lastGoogleSignInWasNewUser) {
      // Backend can't create an account from Google alone (needs a phone
      // number + password) — flip to Sign Up, pre-filled with the Google
      // name/email, to collect the rest. See AuthRepository docs.
      AppToast.show(context, "Almost there — just need a phone number to finish setting up your account");
      widget.onSwitchToSignUp();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_useOtp) ...[
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LabeledTextField(
                  label: 'Phone / Email',
                  controller: _idController,
                  hintText: 'Enter phone or email',
                  validator: Validators.phoneOrEmail,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.lg),
                LabeledTextField(
                  label: 'Password',
                  controller: _passwordController,
                  hintText: 'Enter password',
                  obscureText: true,
                  validator: Validators.password,
                  textInputAction: TextInputAction.done,
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(() => _useOtp = true),
              child: Text('Use OTP instead', style: AppTextStyles.bodyMedium(color: AppColors.primary)),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Sign In',
            trailingArrow: true,
            isLoading: auth.isBusy,
            onPressed: () => _submitPassword(auth),
          ),
        ] else ...[
          LabeledTextField(
            label: 'Phone Number',
            controller: _otpPhoneController,
            hintText: 'Enter 10-digit phone number',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
            label: 'Send OTP',
            trailingArrow: true,
            isLoading: auth.isBusy,
            onPressed: () => _submitSendOtp(auth),
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(() => _useOtp = false),
              child: Text('Use password instead', style: AppTextStyles.bodyMedium(color: AppColors.primary)),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: Text('or', style: AppTextStyles.bodyMedium()),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        GoogleSignInButton(isLoading: auth.isBusy, onPressed: () => _google(auth)),
        const SizedBox(height: AppSpacing.xl),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('New here? ', style: AppTextStyles.bodyMedium()),
            GestureDetector(
              onTap: widget.onSwitchToSignUp,
              child: Text(
                'Create an account',
                style: AppTextStyles.bodyMedium(color: AppColors.primary).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
