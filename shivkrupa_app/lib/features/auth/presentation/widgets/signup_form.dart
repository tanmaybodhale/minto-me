import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../domain/entities/address_entity.dart';
import '../providers/auth_provider.dart';
import 'google_sign_in_button.dart';
import 'labeled_text_field.dart';

/// Sign Up tab body — mirrors the web form exactly (UI Images/06_signup.png):
/// Full Name, Phone Number, Email (optional), Password, expandable
/// "+ Add Address Details (Optional)". See FLUTTER_APP_SPEC.md §6.
class SignupForm extends StatefulWidget {
  const SignupForm({super.key, required this.onSwitchToSignIn});

  final VoidCallback onSwitchToSignIn;

  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _streetController = TextEditingController();
  final _areaController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  bool _showAddress = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill from a just-completed "new Google user" sign-in attempt —
    // see AuthProvider.signInWithGoogle / AuthRepository docs for why the
    // backend can't finish account creation from Google alone.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.lastGoogleSignInWasNewUser) {
        _nameController.text = auth.lastGoogleName ?? '';
        _emailController.text = auth.lastGoogleEmail ?? '';
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _streetController.dispose();
    _areaController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    super.dispose();
  }

  Future<void> _submit(AuthProvider auth) async {
    if (!_formKey.currentState!.validate()) return;

    AddressEntity? address;
    if (_showAddress && _streetController.text.trim().isNotEmpty) {
      address = AddressEntity(
        street: _streetController.text.trim(),
        area: _areaController.text.trim().isEmpty ? null : _areaController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
      );
    }

    final ok = await auth.signup(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
      password: _passwordController.text,
      address: address,
    );
    if (!mounted) return;
    if (ok) {
      context.go('/home');
    } else {
      AppToast.error(context, auth.errorMessage ?? 'Signup failed');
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
      setState(() {
        _nameController.text = auth.lastGoogleName ?? '';
        _emailController.text = auth.lastGoogleEmail ?? '';
      });
      AppToast.show(context, 'Just need a phone number and password to finish setting up your account');
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LabeledTextField(
            label: 'Full Name',
            controller: _nameController,
            validator: (v) => Validators.required(v, field: 'Full name'),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.lg),
          LabeledTextField(
            label: 'Phone Number',
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            validator: Validators.phone,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.lg),
          LabeledTextField(
            label: 'Email (optional)',
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.optionalEmail,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.lg),
          LabeledTextField(
            label: 'Password',
            controller: _passwordController,
            obscureText: true,
            validator: Validators.password,
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: AppSpacing.lg),
          TextButton(
            onPressed: () => setState(() => _showAddress = !_showAddress),
            style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
            child: Text(
              _showAddress ? '− Hide Address Details' : '+ Add Address Details (Optional)',
              style: AppTextStyles.bodyMedium(color: AppColors.primary).copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          if (_showAddress) ...[
            const SizedBox(height: AppSpacing.sm),
            LabeledTextField(label: 'Street Address', controller: _streetController),
            const SizedBox(height: AppSpacing.lg),
            LabeledTextField(label: 'Area / Landmark (optional)', controller: _areaController),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(child: LabeledTextField(label: 'City', controller: _cityController)),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: LabeledTextField(label: 'State', controller: _stateController)),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: 'Create Account',
            trailingArrow: true,
            isLoading: auth.isBusy,
            onPressed: () => _submit(auth),
          ),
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
              Text('Already have an account? ', style: AppTextStyles.bodyMedium()),
              GestureDetector(
                onTap: widget.onSwitchToSignIn,
                child: Text(
                  'Sign In',
                  style: AppTextStyles.bodyMedium(color: AppColors.primary).copyWith(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
