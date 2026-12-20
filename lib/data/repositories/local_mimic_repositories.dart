import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/brand_constants.dart';
import '../models/store_models.dart';
import '../seed/byhanshi_seed.dart';
import 'store_repositories.dart';

/// Complete local mimic repository persisted with SharedPreferences.
/// Lets the entire ByHanshi storefront operate offline/pre-Firebase with
/// real cart persistence, stock updates, OTP sign-in, orders, addresses,
/// coupon evaluation, bag recovery tokens, and bulk enquiries.
class LocalMimicStoreRepository implements StoreDataRepository {
  LocalMimicStoreRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _kUser = 'bh_mimic_user';
  static const _kCart = 'bh_mimic_cart';
  static const _kFavs = 'bh_mimic_favs';
  static const _kAddresses = 'bh_mimic_addresses';
  static const _kOrders = 'bh_mimic_orders';
  static const _kStockOverrides = 'bh_mimic_stock';
  static const _kBulkEnquiries = 'bh_mimic_bulk';
  static const _kRecoveries = 'bh_mimic_recoveries';

  final Map<String, String> _pendingOtps = {};

  @override
  Future<List<HeroSlide>> fetchHeroSlides() async => ByHanshiSeed.heroSlides;

  @override
  Future<List<CollectionModel>> fetchCollections() async =>
      ByHanshiSeed.collections;

  @override
  Future<List<ProductModel>> fetchProducts() async {
    final stockRaw = _prefs.getString(_kStockOverrides);
    final Map<String, int> overrides = {};
    if (stockRaw != null) {
      final decoded = jsonDecode(stockRaw) as Map<String, dynamic>;
      decoded.forEach((k, v) => overrides[k] = (v as num).toInt());
    }
    return ByHanshiSeed.products
        .map((p) =>
            overrides.containsKey(p.slug) ? p.copyWith(stock: overrides[p.slug]) : p)
        .toList();
  }

  @override
  Future<List<FeedbackItem>> fetchFeedbackGallery() async =>
      ByHanshiSeed.feedbackGallery;

  @override
  Future<CmsPage?> fetchCmsPage(String slug) async =>
      ByHanshiSeed.cmsPages[slug];

  @override
  Future<CouponModel?> validateCoupon(String code, int subtotalInr) async {
    final normalized = code.trim().toUpperCase();
    for (final c in ByHanshiSeed.coupons) {
      if (c.code == normalized && c.isActive) {
        return c;
      }
    }
    return null;
  }

  @override
  Future<UserProfile?> getCurrentUser() async {
    final raw = _prefs.getString(_kUser);
    if (raw == null) return null;
    return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<({String verificationId, String? demoOtp})> sendOtp(
      String phone) async {
    final clean = phone.replaceAll(RegExp(r'\D'), '');
    final otp = (100000 + Random().nextInt(900000)).toString();
    final vid = 'mimic-vid-${DateTime.now().millisecondsSinceEpoch}';
    _pendingOtps[vid] = otp;
    _pendingOtps['last_$clean'] = otp;
    return (verificationId: vid, demoOtp: otp);
  }

  @override
  Future<UserProfile> verifyOtp({
    required String phone,
    required String verificationId,
    required String otp,
  }) async {
    final expected = _pendingOtps[verificationId];
    if (expected == null || otp.trim() != expected) {
      throw StateError('Invalid OTP code. Please check the code and try again.');
    }
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    final existing = await getCurrentUser();
    final profile = UserProfile(
      uid: 'mimic-$cleanPhone',
      phone: cleanPhone,
      name: existing?.name.isNotEmpty == true ? existing!.name : 'Hanshika',
      email: existing?.email ?? '',
      isGuest: false,
    );
    await _prefs.setString(_kUser, jsonEncode(profile.toJson()));

    // Seed demo order & address once on first login so Account page showcases everything
    if (!_prefs.containsKey(_kOrders)) {
      await _prefs.setString(
        _kOrders,
        jsonEncode(ByHanshiSeed.demoOrders.map((o) => o.toJson()).toList()),
      );
    }
    if (!_prefs.containsKey(_kAddresses)) {
      await _prefs.setString(
        _kAddresses,
        jsonEncode(ByHanshiSeed.demoAddresses.map((a) => a.toJson()).toList()),
      );
    }
    return profile;
  }

  @override
  Future<void> signOut() async {
    await _prefs.remove(_kUser);
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    await _prefs.setString(_kUser, jsonEncode(profile.toJson()));
    return profile;
  }

  @override
  Future<List<CartItem>> loadCart() async {
    final raw = _prefs.getString(_kCart);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveCart(List<CartItem> items) async {
    await _prefs.setString(
      _kCart,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  @override
  Future<Set<String>> loadFavourites() async {
    final list = _prefs.getStringList(_kFavs);
    return list == null ? <String>{} : list.toSet();
  }

  @override
  Future<void> saveFavourites(Set<String> slugs) async {
    await _prefs.setStringList(_kFavs, slugs.toList());
  }

  @override
  Future<String> createCartRecoveryLink({
    required String contact,
    required List<CartItem> items,
  }) async {
    final token =
        'bh${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}';
    final existingRaw = _prefs.getString(_kRecoveries);
    final Map<String, dynamic> map = existingRaw != null
        ? jsonDecode(existingRaw) as Map<String, dynamic>
        : {};
    map[token] = {
      'contact': contact,
      'items': items.map((i) => i.toJson()).toList(),
      'createdAt': DateTime.now().toIso8601String(),
    };
    await _prefs.setString(_kRecoveries, jsonEncode(map));
    return token;
  }

  @override
  Future<List<CartItem>> recoverCart(String token) async {
    final raw = _prefs.getString(_kRecoveries);
    if (raw == null) return [];
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final entry = map[token] as Map<String, dynamic>?;
    if (entry == null) return [];
    return (entry['items'] as List<dynamic>)
        .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<AddressModel>> loadAddresses() async {
    final raw = _prefs.getString(_kAddresses);
    if (raw == null) return ByHanshiSeed.demoAddresses;
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => AddressModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<AddressModel>> saveAddress(AddressModel address) async {
    final current = List<AddressModel>.from(await loadAddresses());
    final resolvedId = address.id.isEmpty
        ? 'addr-${DateTime.now().millisecondsSinceEpoch}'
        : address.id;
    final updated = address.copyWith(id: resolvedId);

    final idx = current.indexWhere((a) => a.id == resolvedId);
    if (idx >= 0) {
      current[idx] = updated;
    } else {
      current.insert(0, updated);
    }

    final normalized = updated.isDefault
        ? current
            .map((a) => a.copyWith(isDefault: a.id == updated.id))
            .toList()
        : current;
    await _prefs.setString(
      _kAddresses,
      jsonEncode(normalized.map((a) => a.toJson()).toList()),
    );
    return normalized;
  }

  @override
  Future<List<AddressModel>> deleteAddress(String addressId) async {
    final current = List<AddressModel>.from(await loadAddresses())
      ..removeWhere((a) => a.id == addressId);
    await _prefs.setString(
      _kAddresses,
      jsonEncode(current.map((a) => a.toJson()).toList()),
    );
    return current;
  }

  @override
  Future<List<OrderModel>> loadOrders() async {
    final raw = _prefs.getString(_kOrders);
    if (raw == null) return ByHanshiSeed.demoOrders;
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<OrderModel?> fetchOrder(String orderId) async {
    final orders = await loadOrders();
    for (final o in orders) {
      if (o.id == orderId || o.orderNumber == orderId) return o;
    }
    return null;
  }

  @override
  Future<OrderModel> createOrder({
    required List<CartItem> items,
    required AddressModel shippingAddress,
    required String paymentMethod,
    required bool markPaidImmediately,
    String? couponCode,
    int discountInr = 0,
    String note = '',
  }) async {
    final subtotal = items.fold<int>(0, (sum, i) => sum + i.lineTotalInr);
    final shipping =
        subtotal >= BrandConstants.freeShippingThresholdInr ? 0 : BrandConstants.standardShippingFeeInr;
    final total = max(0, subtotal - discountInr + shipping);
    final now = DateTime.now();
    final orderId = 'ord-${now.millisecondsSinceEpoch}';
    final orderNumber =
        'BH-${now.year}-${(1000 + Random().nextInt(8999)).toString()}';

    final order = OrderModel(
      id: orderId,
      orderNumber: orderNumber,
      createdAt: now,
      status: markPaidImmediately ? OrderStatus.confirmed : OrderStatus.pending,
      items: items
          .map((c) => OrderItem(
                productId: c.productId,
                slug: c.slug,
                title: c.title,
                variantLabel: c.variantLabel,
                imagePath: c.imagePath,
                unitPriceInr: c.unitPriceInr,
                quantity: c.quantity,
              ))
          .toList(),
      subtotalInr: subtotal,
      discountInr: discountInr,
      shippingInr: shipping,
      totalInr: total,
      paymentMethod: paymentMethod,
      paymentPaid: markPaidImmediately,
      shippingAddress: shippingAddress,
      couponCode: couponCode,
      note: note,
      tracking: markPaidImmediately
          ? [
              ShipmentTracking(
                carrier: 'ByHanshi Dispatch Desk',
                trackingNumber: 'PACK-${now.millisecondsSinceEpoch % 100000}',
                statusNote: 'Order confirmed · Preparing cushioned packaging',
                updatedAt: now,
              ),
            ]
          : const [],
    );

    final orders = List<OrderModel>.from(await loadOrders())..insert(0, order);
    await _prefs.setString(
      _kOrders,
      jsonEncode(orders.map((o) => o.toJson()).toList()),
    );

    // Decrement local mimic stock overrides
    final products = await fetchProducts();
    final stockRaw = _prefs.getString(_kStockOverrides);
    final Map<String, int> overrides = stockRaw != null
        ? (jsonDecode(stockRaw) as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, (v as num).toInt()))
        : {};
    for (final item in items) {
      final prod = products.where((p) => p.slug == item.slug).firstOrNull;
      if (prod != null) {
        overrides[item.slug] = max(0, prod.stock - item.quantity);
      }
    }
    await _prefs.setString(_kStockOverrides, jsonEncode(overrides));
    return order;
  }

  @override
  Future<OrderModel> markOrderPaid(String orderId) async {
    final orders = List<OrderModel>.from(await loadOrders());
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx < 0) throw StateError('Order not found');
    final now = DateTime.now();
    final updated = orders[idx].copyWith(
      paymentPaid: true,
      status: OrderStatus.confirmed,
      tracking: [
        ...orders[idx].tracking,
        ShipmentTracking(
          carrier: 'ByHanshi Dispatch Desk',
          trackingNumber: 'PAY-${now.millisecondsSinceEpoch % 100000}',
          statusNote: 'Payment received · Queued for dispatch',
          updatedAt: now,
        ),
      ],
    );
    orders[idx] = updated;
    await _prefs.setString(
      _kOrders,
      jsonEncode(orders.map((o) => o.toJson()).toList()),
    );
    return updated;
  }

  @override
  Future<OrderModel> advanceMimicOrderStatus(String orderId) async {
    final orders = List<OrderModel>.from(await loadOrders());
    final idx = orders.indexWhere((o) => o.id == orderId);
    if (idx < 0) throw StateError('Order not found');
    final current = orders[idx];
    final nextStatus = switch (current.status) {
      OrderStatus.pending => OrderStatus.confirmed,
      OrderStatus.confirmed => OrderStatus.transit,
      OrderStatus.transit => OrderStatus.complete,
      OrderStatus.complete => OrderStatus.complete,
      OrderStatus.cancelled => OrderStatus.cancelled,
    };
    final updated = current.copyWith(
      status: nextStatus,
      paymentPaid:
          current.paymentPaid || nextStatus != OrderStatus.pending,
      tracking: [
        ...current.tracking,
        ShipmentTracking(
          carrier: 'Delhivery Express',
          trackingNumber: 'DLV${current.createdAt.millisecondsSinceEpoch % 1000000}',
          statusNote: 'Status updated to ${nextStatus.label}',
          updatedAt: DateTime.now(),
        ),
      ],
    );
    orders[idx] = updated;
    await _prefs.setString(
      _kOrders,
      jsonEncode(orders.map((o) => o.toJson()).toList()),
    );
    return updated;
  }

  @override
  Future<void> submitBulkEnquiry(BulkEnquiry enquiry) async {
    final raw = _prefs.getString(_kBulkEnquiries);
    final List<dynamic> list = raw != null ? jsonDecode(raw) as List<dynamic> : [];
    list.insert(0, enquiry.toJson());
    await _prefs.setString(_kBulkEnquiries, jsonEncode(list));
  }
}
