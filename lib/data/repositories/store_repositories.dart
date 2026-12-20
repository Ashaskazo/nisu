import '../models/store_models.dart';
import '../../firebase_options.dart';

enum BackendMode { localMimic, firebase }

abstract final class AppBackendConfig {
  /// Automatically uses Firebase once `DefaultFirebaseOptions.isConfigured` is set to true
  /// (after running `flutterfire configure`). Until then, runs in full Local Mimic Mode.
  static BackendMode get activeMode => DefaultFirebaseOptions.isConfigured
      ? BackendMode.firebase
      : BackendMode.localMimic;

  static bool get isFirebaseActive => activeMode == BackendMode.firebase;
}

abstract interface class StoreDataRepository {
  Future<List<HeroSlide>> fetchHeroSlides();
  Future<List<CollectionModel>> fetchCollections();
  Future<List<ProductModel>> fetchProducts();
  Future<List<FeedbackItem>> fetchFeedbackGallery();
  Future<CmsPage?> fetchCmsPage(String slug);
  Future<CouponModel?> validateCoupon(String code, int subtotalInr);

  // User state
  Future<UserProfile?> getCurrentUser();
  Future<({String verificationId, String? demoOtp})> sendOtp(String phone);
  Future<UserProfile> verifyOtp({
    required String phone,
    required String verificationId,
    required String otp,
  });
  Future<void> signOut();
  Future<UserProfile> updateProfile(UserProfile profile);

  // Cart & Favourites
  Future<List<CartItem>> loadCart();
  Future<void> saveCart(List<CartItem> items);
  Future<Set<String>> loadFavourites();
  Future<void> saveFavourites(Set<String> slugs);
  Future<String> createCartRecoveryLink({
    required String contact,
    required List<CartItem> items,
  });
  Future<List<CartItem>> recoverCart(String token);

  // Addresses
  Future<List<AddressModel>> loadAddresses();
  Future<List<AddressModel>> saveAddress(AddressModel address);
  Future<List<AddressModel>> deleteAddress(String addressId);

  // Orders & Payment Mimic
  Future<List<OrderModel>> loadOrders();
  Future<OrderModel?> fetchOrder(String orderId);
  Future<OrderModel> createOrder({
    required List<CartItem> items,
    required AddressModel shippingAddress,
    required String paymentMethod,
    required bool markPaidImmediately,
    String? couponCode,
    int discountInr = 0,
    String note = '',
  });
  Future<OrderModel> markOrderPaid(String orderId);
  Future<OrderModel> advanceMimicOrderStatus(String orderId);

  // Bulk Enquiries
  Future<void> submitBulkEnquiry(BulkEnquiry enquiry);
}
