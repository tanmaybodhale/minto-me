import 'package:flutter/material.dart';

import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/contact_chip.dart';
import '../../../../core/widgets/logo_mark.dart';
import '../widgets/auth_tab_switcher.dart';
import '../widgets/login_form.dart';
import '../widgets/signup_form.dart';

/// Combined Sign In / Sign Up screen — matches UI Images/06_signup.png and
/// 07_signin.png: logo + brand name + tagline + phone chip above a card
/// with the tab switcher. Admin login link from the web is intentionally
/// omitted — admin functionality is out of scope for this app (§3).
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, this.startOnSignUp = false});

  final bool startOnSignUp;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late bool _isSignIn = !widget.startOnSignUp;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.heroGradient),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              children: [
                const SizedBox(height: AppSpacing.xl),
                const LogoMark(size: 72),
                const SizedBox(height: AppSpacing.lg),
                Text('Shivkrupa Emporium', style: AppTextStyles.h1()),
                const SizedBox(height: AppSpacing.xs),
                Text('YOUR NEIGHBOURHOOD EVERYTHING STORE', style: AppTextStyles.caption()),
                const SizedBox(height: AppSpacing.lg),
                const ContactChip(),
                const SizedBox(height: AppSpacing.xxl),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AuthTabSwitcher(
                        isSignIn: _isSignIn,
                        onChanged: (value) => setState(() => _isSignIn = value),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      if (_isSignIn)
                        LoginForm(onSwitchToSignUp: () => setState(() => _isSignIn = false))
                      else
                        SignupForm(onSwitchToSignIn: () => setState(() => _isSignIn = true)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
