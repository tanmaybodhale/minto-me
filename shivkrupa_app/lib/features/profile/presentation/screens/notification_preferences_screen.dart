import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/storage/secure_storage_service.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Notification preferences toggle — FLUTTER_APP_SPEC.md §6 (Profile).
/// Stored locally only; actual push delivery depends on FCM setup
/// (Phase 5, blocked on the real Firebase project config files) — this
/// toggle just remembers the user's stated preference in the meantime.
class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  State<NotificationPreferencesScreen> createState() => _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState extends State<NotificationPreferencesScreen> {
  final _storage = SecureStorageService();
  static const _key = 'push_notifications_enabled';

  bool _enabled = true;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _storage.readFlag(_key).then((value) {
      if (!mounted) return;
      setState(() {
        _enabled = value;
        _loaded = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Preferences')),
      body: _loaded
          ? ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                SwitchListTile(
                  title: Text('Push Notifications', style: AppTextStyles.h3()),
                  subtitle: Text('Order updates and offers', style: AppTextStyles.bodyMedium()),
                  value: _enabled,
                  onChanged: (value) {
                    setState(() => _enabled = value);
                    _storage.saveFlag(_key, value);
                  },
                ),
              ],
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}
