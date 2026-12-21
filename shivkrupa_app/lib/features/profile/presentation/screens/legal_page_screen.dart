import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Generic static legal page — Terms of Service / Privacy Policy content
/// is placeholder copy until the real legal text is supplied; required
/// before app store submission per FLUTTER_APP_SPEC.md §6 (Profile/Account).
class LegalPageScreen extends StatelessWidget {
  const LegalPageScreen({super.key, required this.title, required this.body});

  final String title;
  final String body;

  factory LegalPageScreen.terms() => const LegalPageScreen(
        title: 'Terms of Service',
        body: '''Placeholder Terms of Service — replace with the real legal text before app store submission.

By using the Shivkrupa Emporium app, you agree to purchase products subject to availability, pricing, and delivery terms as shown at checkout. Orders are fulfilled on a best-effort basis from our Jalna store.

Cash on Delivery orders must be paid in full to the delivery agent on receipt. Online payment is not yet available.

For questions, contact us using the Help / Support option in your Profile.''',
      );

  factory LegalPageScreen.privacy() => const LegalPageScreen(
        title: 'Privacy Policy',
        body: '''Placeholder Privacy Policy — replace with the real legal text before app store submission.

We collect your name, phone number, email (optional), and delivery addresses to process orders and communicate with you about them. We do not sell your data to third parties.

Order history and saved addresses are stored securely and are accessible only to you through your account. You may request deletion of your account and associated data at any time from Profile > Delete Account.''',
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Text(body, style: AppTextStyles.bodyLarge()),
      ),
    );
  }
}
