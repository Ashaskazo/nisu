import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/brand_constants.dart';
import '../data/models/store_models.dart';
import '../data/repositories/firebase_repositories.dart';
import '../data/repositories/local_mimic_repositories.dart';
import '../data/repositories/store_repositories.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final storeRepositoryProvider = Provider<StoreDataRepository>((ref) {
  if (AppBackendConfig.isFirebaseActive) {
    return FirebaseStoreRepository();
  }
  return LocalMimicStoreRepository(ref.watch(sharedPreferencesProvider));
});

// --- Catalog & CMS Data Providers ---

final heroSlidesProvider = FutureProvider<List<HeroSlide>>((ref) {
  return ref.watch(storeRepositoryProvider).fetchHeroSlides();
});

final collectionsProvider = FutureProvider<List<CollectionModel>>((ref) {
  return ref.watch(storeRepositoryProvider).fetchCollections();
});

final productsProvider = FutureProvider<List<ProductModel>>((ref) {
  return ref.watch(storeRepositoryProvider).fetchProducts();
});

final feedbackGalleryProvider = FutureProvider<List<FeedbackItem>>((ref) {
  return ref.watch(storeRepositoryProvider).fetchFeedbackGallery();
});

final cmsPageProvider =
    FutureProvider.family<CmsPage?, String>((ref, slug) {
  return ref.watch(storeRepositoryProvider).fetchCmsPage(slug);
});

final orderByIdProvider =
    FutureProvider.family<OrderModel?, String>((ref, orderId) async {
  // Watch orders list so updates re-emit cleanly
  final orders = ref.watch(ordersProvider).valueOrNull;
  if (orders != null) {
    final match = orders.where((o) => o.id == orderId || o.orderNumber == orderId).firstOrNull;
    if (match != null) return match;
  }
  return ref.watch(storeRepositoryProvider).fetchOrder(orderId);
});

// --- Toast & Bag Bounce UI Signals ---

class ToastController extends Notifier<({int id, String message})?> {
  Timer? _timer;

  @override
  ({int id, String message})? build() {
    ref.onDispose(() => _timer?.cancel());
    return null;
  }

  void show(String message) {
    _timer?.cancel();
    state = (id: DateTime.now().microsecondsSinceEpoch, message: message);
    _timer = Timer(const Duration(seconds: 4), () {
      state = null;
    });
  }
}

final toastProvider =
    NotifierProvider<ToastController, ({int id, String message})?>(
  ToastController.new,
);

final bagBounceTickProvider = StateProvider<int>((ref) => 0);

// --- Authentication & Profile ---

class AuthNotifier extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() {
    return ref.watch(storeRepositoryProvider).getCurrentUser();
  }

  Future<({String verificationId, String? demoOtp})> sendOtp(String phone) {
    return ref.read(storeRepositoryProvider).sendOtp(phone);
  }

  Future<UserProfile> verifyOtp({
    required String phone,
    required String verificationId,
    required String otp,
  }) async {
    final user = await ref.read(storeRepositoryProvider).verifyOtp(
          phone: phone,
          verificationId: verificationId,
          otp: otp,
        );
    state = AsyncData(user);
    ref.invalidate(addressesProvider);
    ref.invalidate(ordersProvider);
    return user;
  }

  Future<void> updateProfile(UserProfile profile) async {
    final saved =
        await ref.read(storeRepositoryProvider).updateProfile(profile);
    state = AsyncData(saved);
    ref.read(toastProvider.notifier).show('Profile updated.');
  }

  Future<void> signOut() async {
    await ref.read(storeRepositoryProvider).signOut();
    state = const AsyncData(null);
    ref.read(toastProvider.notifier).show('Signed out.');
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, UserProfile?>(
  AuthNotifier.new,
);

// --- Cart / Shopping Bag ---

@immutable
class CartState {
  const CartState({
    this.items = const [],
    this.appliedCoupon,
    this.isLoaded = false,
  });

  final List<CartItem> items;
  final CouponModel? appliedCoupon;
  final bool isLoaded;

  int get totalCount => items.fold<int>(0, (sum, i) => sum + i.quantity);
  int get subtotalInr => items.fold<int>(0, (sum, i) => sum + i.lineTotalInr);
  int get discountInr => appliedCoupon?.calculateDiscount(subtotalInr) ?? 0;
  int get shippingInr => items.isEmpty ||
          subtotalInr >= BrandConstants.freeShippingThresholdInr
      ? 0
      : BrandConstants.standardShippingFeeInr;
  int get totalInr => max(0, subtotalInr - discountInr + shippingInr);
  int get remainingForFreeShipping =>
      max(0, BrandConstants.freeShippingThresholdInr - subtotalInr);

  CartState copyWith({
    List<CartItem>? items,
    CouponModel? appliedCoupon,
    bool clearCoupon = false,
    bool? isLoaded,
  }) {
    return CartState(
      items: items ?? this.items,
      appliedCoupon: clearCoupon ? null : (appliedCoupon ?? this.appliedCoupon),
      isLoaded: isLoaded ?? this.isLoaded,
    );
  }
}

class CartNotifier extends Notifier<CartState> {
  @override
  CartState build() {
    _hydrate();
    return const CartState();
  }

  Future<void> _hydrate() async {
    final loaded = await ref.read(storeRepositoryProvider).loadCart();
    state = state.copyWith(items: loaded, isLoaded: true);
  }

  Future<void> addProduct(
    ProductModel product, {
    ProductVariant? variant,
    int quantity = 1,
  }) async {
    final unitPrice = variant?.priceInr ?? product.priceInr;
    final maxStock = min(
      BrandConstants.maxItemQuantity,
      variant?.stock ?? product.stock,
    );
    if (maxStock <= 0) {
      ref.read(toastProvider.notifier).show('${product.title} is sold out.');
      return;
    }

    final newItem = CartItem(
      productId: product.id,
      slug: product.slug,
      title: product.title,
      categoryName: product.categoryName,
      imagePath: product.primaryImage,
      unitPriceInr: unitPrice,
      quantity: quantity.clamp(1, maxStock),
      maxStock: maxStock,
      variantId: variant?.id,
      variantLabel: variant?.label,
    );

    final list = List<CartItem>.from(state.items);
    final idx = list.indexWhere((i) => i.key == newItem.key);
    if (idx >= 0) {
      final combined = min(maxStock, list[idx].quantity + quantity);
      list[idx] = list[idx].copyWith(quantity: combined);
    } else {
      list.add(newItem);
    }

    state = state.copyWith(items: list);
    await ref.read(storeRepositoryProvider).saveCart(list);
    ref.read(bagBounceTickProvider.notifier).update((v) => v + 1);
    ref
        .read(toastProvider.notifier)
        .show('Added ${product.title} to your bag.');
  }

  Future<void> updateQuantity(String itemKey, int quantity) async {
    final list = List<CartItem>.from(state.items);
    final idx = list.indexWhere((i) => i.key == itemKey);
    if (idx < 0) return;

    if (quantity <= 0) {
      list.removeAt(idx);
    } else {
      final clamped = quantity.clamp(1, list[idx].maxStock);
      list[idx] = list[idx].copyWith(quantity: clamped);
    }
    state = state.copyWith(items: list);
    await ref.read(storeRepositoryProvider).saveCart(list);
  }

  Future<void> removeItem(String itemKey) async {
    final list = state.items.where((i) => i.key != itemKey).toList();
    state = state.copyWith(items: list);
    await ref.read(storeRepositoryProvider).saveCart(list);
    ref.read(toastProvider.notifier).show('Removed item from your bag.');
  }

  Future<String?> applyCoupon(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return 'Enter a promo code.';
    final coupon = await ref
        .read(storeRepositoryProvider)
        .validateCoupon(normalized, state.subtotalInr);
    if (coupon == null) {
      return 'Coupon "$normalized" is invalid. Try HANSHI10, WELCOME100, or FESTIVE15.';
    }
    if (state.subtotalInr < coupon.minOrderInr) {
      return 'Minimum order of ₹${coupon.minOrderInr} required for ${coupon.code}.';
    }
    state = state.copyWith(appliedCoupon: coupon);
    ref.read(toastProvider.notifier).show('${coupon.code} applied!');
    return null;
  }

  void removeCoupon() {
    state = state.copyWith(clearCoupon: true);
  }

  Future<void> clear() async {
    state = const CartState(items: [], isLoaded: true);
    await ref.read(storeRepositoryProvider).saveCart(const []);
  }

  Future<String> createRecoveryToken(String contact) {
    return ref.read(storeRepositoryProvider).createCartRecoveryLink(
          contact: contact,
          items: state.items,
        );
  }

  Future<int> restoreFromRecoveryToken(String token) async {
    final recovered =
        await ref.read(storeRepositoryProvider).recoverCart(token);
    if (recovered.isEmpty) return 0;
    state = state.copyWith(items: recovered);
    await ref.read(storeRepositoryProvider).saveCart(recovered);
    return recovered.length;
  }
}

final cartProvider = NotifierProvider<CartNotifier, CartState>(CartNotifier.new);

// --- Favourites / Wishlist ---

class FavouritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    _hydrate();
    return <String>{};
  }

  Future<void> _hydrate() async {
    final saved = await ref.read(storeRepositoryProvider).loadFavourites();
    state = saved;
  }

  Future<void> toggle(String slug, {String? productTitle}) async {
    final next = Set<String>.from(state);
    final added = next.add(slug);
    if (!added) {
      next.remove(slug);
    }
    state = next;
    await ref.read(storeRepositoryProvider).saveFavourites(next);
    final label = productTitle ?? 'item';
    ref.read(toastProvider.notifier).show(
          added
              ? 'Saved $label to favourites.'
              : 'Removed $label from favourites.',
        );
  }
}

final favouritesProvider =
    NotifierProvider<FavouritesNotifier, Set<String>>(FavouritesNotifier.new);

// --- Addresses ---

class AddressesNotifier extends AsyncNotifier<List<AddressModel>> {
  @override
  Future<List<AddressModel>> build() {
    return ref.watch(storeRepositoryProvider).loadAddresses();
  }

  Future<void> saveAddress(AddressModel address) async {
    final next = await ref.read(storeRepositoryProvider).saveAddress(address);
    state = AsyncData(next);
    ref.read(toastProvider.notifier).show('Address saved.');
  }

  Future<void> deleteAddress(String id) async {
    final next = await ref.read(storeRepositoryProvider).deleteAddress(id);
    state = AsyncData(next);
    ref.read(toastProvider.notifier).show('Address removed.');
  }
}

final addressesProvider =
    AsyncNotifierProvider<AddressesNotifier, List<AddressModel>>(
  AddressesNotifier.new,
);

// --- Orders ---

class OrdersNotifier extends AsyncNotifier<List<OrderModel>> {
  @override
  Future<List<OrderModel>> build() {
    return ref.watch(storeRepositoryProvider).loadOrders();
  }

  Future<OrderModel> placeOrder({
    required AddressModel shippingAddress,
    required String paymentMethod,
    required bool markPaidImmediately,
    String note = '',
  }) async {
    final cart = ref.read(cartProvider);
    final order = await ref.read(storeRepositoryProvider).createOrder(
          items: cart.items,
          shippingAddress: shippingAddress,
          paymentMethod: paymentMethod,
          markPaidImmediately: markPaidImmediately,
          couponCode: cart.appliedCoupon?.code,
          discountInr: cart.discountInr,
          note: note,
        );
    await ref.read(cartProvider.notifier).clear();
    ref.invalidate(productsProvider);
    final current = await ref.read(storeRepositoryProvider).loadOrders();
    state = AsyncData(current);
    return order;
  }

  Future<OrderModel> completePayment(String orderId) async {
    final updated =
        await ref.read(storeRepositoryProvider).markOrderPaid(orderId);
    final list = await ref.read(storeRepositoryProvider).loadOrders();
    state = AsyncData(list);
    ref.read(toastProvider.notifier).show('Payment confirmed for ${updated.orderNumber}.');
    return updated;
  }

  Future<OrderModel> advanceStatus(String orderId) async {
    final updated =
        await ref.read(storeRepositoryProvider).advanceMimicOrderStatus(orderId);
    final list = await ref.read(storeRepositoryProvider).loadOrders();
    state = AsyncData(list);
    ref.read(toastProvider.notifier).show('Order updated to ${updated.status.label}.');
    return updated;
  }
}

final ordersProvider =
    AsyncNotifierProvider<OrdersNotifier, List<OrderModel>>(OrdersNotifier.new);
