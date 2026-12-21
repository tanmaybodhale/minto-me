import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../core/theme/theme_provider.dart';
import '../core/widgets/connectivity_banner.dart';
import '../features/cart/presentation/providers/cart_provider.dart';
import '../features/checkout/presentation/providers/checkout_provider.dart';
import 'router.dart';
import 'service_locator.dart';

/// MaterialApp root + MultiProvider wiring — FLUTTER_APP_SPEC.md §4.
/// Global providers are registered once here; screen-scoped ones (e.g.
/// ProductDetailProvider) are built per-route in router.dart. Both share
/// ServiceLocator's single set of repositories.
class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    final locator = ServiceLocator.instance;

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => locator.buildAuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => locator.buildCatalogProvider()),
        ChangeNotifierProvider(create: (_) => locator.buildWishlistProvider()),
        ChangeNotifierProvider(create: (_) => locator.buildOrderProvider()),
        ChangeNotifierProvider(create: (_) => locator.buildPaymentProvider()),
        ChangeNotifierProvider(create: (_) => CheckoutProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp.router(
            title: 'Shivkrupa Emporium',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeProvider.mode,
            routerConfig: AppRouter.router,
            builder: (context, child) => ConnectivityBanner(child: child ?? const SizedBox.shrink()),
          );
        },
      ),
    );
  }
}
