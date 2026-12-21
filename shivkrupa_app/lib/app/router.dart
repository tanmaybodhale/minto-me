import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../features/auth/presentation/screens/auth_screen.dart';
import '../features/auth/presentation/screens/otp_verify_screen.dart';
import '../features/checkout/presentation/screens/checkout_screen.dart';
import '../features/orders/presentation/screens/order_confirmation_screen.dart';
import '../features/orders/presentation/screens/order_failure_screen.dart';
import '../features/payment/presentation/screens/payment_method_screen.dart';
import '../features/product/presentation/screens/product_detail_screen.dart';
import '../features/profile/presentation/screens/addresses_screen.dart';
import '../features/splash/presentation/screens/splash_screen.dart';
import '../features/wishlist/presentation/screens/wishlist_screen.dart';
import 'main_shell.dart';
import 'service_locator.dart';

/// Centralized route table — FLUTTER_APP_SPEC.md §4. Routes are added
/// feature-by-feature as each phase of the build roadmap (§11) is built.
/// Auth-guarded redirects live in AuthProvider-driven screens (splash
/// decides the first route; deep-linking guards are added once more
/// screens exist to guard).
class AppRouter {
  const AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(
        path: '/auth',
        builder: (context, state) => AuthScreen(startOnSignUp: state.uri.queryParameters['signup'] == 'true'),
      ),
      GoRoute(
        path: '/auth/otp-verify',
        builder: (context, state) => OtpVerifyScreen(phone: state.extra as String? ?? ''),
      ),
      GoRoute(path: '/home', builder: (context, state) => const MainShell()),
      GoRoute(
        path: '/product/:id',
        builder: (context, state) {
          return ChangeNotifierProvider(
            create: (_) => ServiceLocator.instance.buildProductDetailProvider(),
            child: ProductDetailScreen(productId: state.pathParameters['id']!),
          );
        },
      ),
      GoRoute(path: '/checkout', builder: (context, state) => const CheckoutScreen()),
      GoRoute(path: '/payment', builder: (context, state) => const PaymentMethodScreen()),
      GoRoute(path: '/order-confirmation', builder: (context, state) => const OrderConfirmationScreen()),
      GoRoute(
        path: '/order-failure',
        builder: (context, state) => OrderFailureScreen(message: state.extra as String?),
      ),
      GoRoute(path: '/wishlist', builder: (context, state) => const WishlistScreen()),
      GoRoute(path: '/profile/addresses', builder: (context, state) => const AddressesScreen()),
    ],
  );
}
