import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/store_info.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../app/tab_navigation_scope.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'legal_page_screen.dart';
import 'notification_preferences_screen.dart';

/// Profile/account — view profile, logout, account deletion, support,
/// legal pages. FLUTTER_APP_SPEC.md §6 (Profile/Account).
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const CircleAvatar(radius: 28, backgroundColor: AppColors.background, child: Icon(Icons.person, color: AppColors.primary, size: 28)),
                const SizedBox(width: AppSpacing.lg),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user?.name ?? 'Guest', style: AppTextStyles.h2()),
                      Text(user?.phone ?? '', style: AppTextStyles.bodyMedium()),
                      if (user?.email != null) Text(user!.email!, style: AppTextStyles.bodyMedium()),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _tile(context, icon: Icons.location_on_outlined, label: 'Manage Addresses', onTap: () => context.push('/profile/addresses')),
          _tile(context, icon: Icons.receipt_long_outlined, label: 'Order History', onTap: () => TabNavigationScope.of(context)?.call(3)),
          _tile(context, icon: Icons.favorite_border, label: 'Wishlist', onTap: () => context.push('/wishlist')),
          _tile(
            context,
            icon: Icons.notifications_none,
            label: 'Notification Preferences',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotificationPreferencesScreen()),
            ),
          ),
          const Divider(height: AppSpacing.xxxl),
          _tile(
            context,
            icon: Icons.phone_outlined,
            label: 'Help / Support (${StoreInfo.phone})',
            onTap: () => launchUrl(Uri.parse('tel:${StoreInfo.phone}')),
          ),
          _tile(
            context,
            icon: Icons.description_outlined,
            label: 'Terms of Service',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => LegalPageScreen.terms()),
            ),
          ),
          _tile(
            context,
            icon: Icons.privacy_tip_outlined,
            label: 'Privacy Policy',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => LegalPageScreen.privacy()),
            ),
          ),
          const Divider(height: AppSpacing.xxxl),
          _tile(
            context,
            icon: Icons.logout,
            label: 'Logout',
            onTap: () async {
              await auth.logout();
              if (context.mounted) context.go('/auth');
            },
          ),
          _tile(
            context,
            icon: Icons.delete_outline,
            label: 'Delete Account',
            danger: true,
            onTap: () => _confirmDelete(context, auth),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap, bool danger = false}) {
    final color = danger ? AppColors.error : AppColors.textPrimary;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label, style: AppTextStyles.bodyLarge(color: color)),
      trailing: const Icon(Icons.chevron_right, color: AppColors.textSecondary),
      onTap: onTap,
    );
  }

  Future<void> _confirmDelete(BuildContext context, AuthProvider auth) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete your account?'),
        content: const Text(
          'This permanently deletes your account and all your order history. This cannot be undone.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final ok = await auth.deleteAccount();
      if (context.mounted && ok) context.go('/auth');
    }
  }
}
