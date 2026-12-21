import '../core/network/api_client.dart';
import '../core/storage/secure_storage_service.dart';
import '../features/auth/data/datasources/auth_remote_data_source.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/domain/usecases/delete_account_usecase.dart';
import '../features/auth/domain/usecases/get_cached_session_usecase.dart';
import '../features/auth/domain/usecases/google_sign_in_usecase.dart';
import '../features/auth/domain/usecases/login_usecase.dart';
import '../features/auth/domain/usecases/logout_usecase.dart';
import '../features/auth/domain/usecases/manage_addresses_usecase.dart';
import '../features/auth/domain/usecases/resend_otp_usecase.dart';
import '../features/auth/domain/usecases/send_otp_usecase.dart';
import '../features/auth/domain/usecases/signup_usecase.dart';
import '../features/auth/domain/usecases/update_profile_usecase.dart';
import '../features/auth/domain/usecases/verify_otp_usecase.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/catalog/data/datasources/catalog_remote_data_source.dart';
import '../features/catalog/data/repositories/catalog_repository_impl.dart';
import '../features/catalog/domain/repositories/catalog_repository.dart';
import '../features/catalog/domain/usecases/get_all_products_usecase.dart';
import '../features/catalog/domain/usecases/get_product_by_id_usecase.dart';
import '../features/catalog/domain/usecases/get_related_products_usecase.dart';
import '../features/catalog/presentation/providers/catalog_provider.dart';
import '../features/orders/data/datasources/order_remote_data_source.dart';
import '../features/orders/data/repositories/order_repository_impl.dart';
import '../features/orders/domain/repositories/order_repository.dart';
import '../features/orders/domain/usecases/create_order_usecase.dart';
import '../features/orders/domain/usecases/get_order_history_usecase.dart';
import '../features/orders/presentation/providers/order_provider.dart';
import '../features/payment/data/repositories/mock_payment_repository.dart';
import '../features/payment/domain/repositories/payment_repository.dart';
import '../features/payment/domain/usecases/process_payment_usecase.dart';
import '../features/payment/presentation/providers/payment_provider.dart';
import '../features/product/presentation/providers/product_detail_provider.dart';
import '../features/wishlist/data/datasources/wishlist_remote_data_source.dart';
import '../features/wishlist/data/repositories/wishlist_repository_impl.dart';
import '../features/wishlist/domain/repositories/wishlist_repository.dart';
import '../features/wishlist/domain/usecases/get_wishlist_usecase.dart';
import '../features/wishlist/domain/usecases/toggle_wishlist_usecase.dart';
import '../features/wishlist/presentation/providers/wishlist_provider.dart';

/// Composition root: builds each feature's repository/use cases once, so
/// both the root MultiProvider (app.dart, for global providers) and the
/// router (for screen-scoped providers like ProductDetailProvider) share
/// the same ApiClient/repositories instead of duplicating the wiring.
/// FLUTTER_APP_SPEC.md §4.
class ServiceLocator {
  ServiceLocator._() {
    storage = SecureStorageService();
    apiClient = ApiClient(storage: storage);

    authRepository = AuthRepositoryImpl(
      remoteDataSource: AuthRemoteDataSource(apiClient.dio),
      storage: storage,
    );
    catalogRepository = CatalogRepositoryImpl(CatalogRemoteDataSource(apiClient.dio));
    wishlistRepository = WishlistRepositoryImpl(WishlistRemoteDataSource(apiClient.dio));
    orderRepository = OrderRepositoryImpl(OrderRemoteDataSource(apiClient.dio));
    // Isolated per FLUTTER_APP_SPEC.md §9 — swap for a real gateway-backed
    // implementation here only, once the backend has one.
    paymentRepository = const MockPaymentRepository();

    apiClient.onUnauthorized = () async => storage.clearUser();
  }

  static final ServiceLocator instance = ServiceLocator._();

  late final SecureStorageService storage;
  late final ApiClient apiClient;
  late final AuthRepository authRepository;
  late final CatalogRepository catalogRepository;
  late final WishlistRepository wishlistRepository;
  late final OrderRepository orderRepository;
  late final PaymentRepository paymentRepository;

  AuthProvider buildAuthProvider() {
    return AuthProvider(
      sendOtpUseCase: SendOtpUseCase(authRepository),
      resendOtpUseCase: ResendOtpUseCase(authRepository),
      verifyOtpUseCase: VerifyOtpUseCase(authRepository),
      signupUseCase: SignupUseCase(authRepository),
      loginUseCase: LoginUseCase(authRepository),
      googleSignInUseCase: GoogleSignInUseCase(authRepository),
      logoutUseCase: LogoutUseCase(authRepository),
      deleteAccountUseCase: DeleteAccountUseCase(authRepository),
      updateProfileUseCase: UpdateProfileUseCase(authRepository),
      manageAddressesUseCase: ManageAddressesUseCase(authRepository),
      getCachedSessionUseCase: GetCachedSessionUseCase(authRepository),
    );
  }

  CatalogProvider buildCatalogProvider() {
    return CatalogProvider(getAllProductsUseCase: GetAllProductsUseCase(catalogRepository));
  }

  ProductDetailProvider buildProductDetailProvider() {
    return ProductDetailProvider(
      getProductByIdUseCase: GetProductByIdUseCase(catalogRepository),
      getRelatedProductsUseCase: GetRelatedProductsUseCase(catalogRepository),
    );
  }

  WishlistProvider buildWishlistProvider() {
    return WishlistProvider(
      toggleWishlistUseCase: ToggleWishlistUseCase(wishlistRepository),
      getWishlistUseCase: GetWishlistUseCase(wishlistRepository),
    );
  }

  OrderProvider buildOrderProvider() {
    return OrderProvider(
      createOrderUseCase: CreateOrderUseCase(orderRepository),
      getOrderHistoryUseCase: GetOrderHistoryUseCase(orderRepository),
    );
  }

  PaymentProvider buildPaymentProvider() {
    return PaymentProvider(processPaymentUseCase: ProcessPaymentUseCase(paymentRepository));
  }
}
