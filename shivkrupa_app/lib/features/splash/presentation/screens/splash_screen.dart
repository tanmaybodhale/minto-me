import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/logo_mark.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// App splash — logo + brand colors, restores the cached session (if any)
/// then routes to Home or Auth. FLUTTER_APP_SPEC.md §6.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final auth = context.read<AuthProvider>();
    await auth.bootstrap();
    if (!mounted) return;
    context.go(auth.isAuthenticated ? '/home' : '/auth');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.heroGradient),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const LogoMark(size: 88),
              const SizedBox(height: 20),
              Text('Shivkrupa Emporium', style: AppTextStyles.h1()),
              const SizedBox(height: 4),
              Text(
                'YOUR NEIGHBOURHOOD EVERYTHING STORE',
                style: AppTextStyles.caption(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
