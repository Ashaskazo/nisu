import 'dart:async';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../core/constants/brand_constants.dart';
import '../models/store_models.dart';
import '../seed/byhanshi_seed.dart';
import 'store_repositories.dart';

/// Live Cloud Firestore + Firebase Auth repository.
/// Activated automatically once `DefaultFirebaseOptions.isConfigured == true`
/// after running `flutterfire configure`.
class FirebaseStoreRepository implements StoreDataRepository {
  FirebaseStoreRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  ConfirmationResult? _webConfirmation;

  String? get _uid => _auth.currentUser?.uid;

  @override
  Future<List<HeroSlide>> fetchHeroSlides() async {
    final snap = await _db.collection('hero_slides').orderBy('order').get();
    if (snap.docs.isEmpty) return ByHanshiSeed.heroSlides;
    return snap.docs
        .map((d) => HeroSlide.fromJson({'id': d.id, ...d.data()}))
        .toList();
  }

  @override
  Future<List<CollectionModel>> fetchCollections() async {
    final snap =
        await _db.collection('collections').orderBy('sortOrder').get();
    if (snap.docs.isEmpty) return ByHanshiSeed.collections;
    return snap.docs
        .map((d) => CollectionModel.fromJson({'id': d.id, ...d.data()}))
        .toList();
  }

  @override
  Future<List<ProductModel>> fetchProducts() async {
    final snap = await _db.collection('products').get();
    if (snap.docs.isEmpty) return ByHanshiSeed.products;
    return snap.docs
        .map((d) => ProductModel.fromJson({'id': d.id, ...d.data()}))
        .toList();
  }

  @override
  Future<List<FeedbackItem>> fetchFeedbackGallery() async {
    final snap =
        await _db.collection('feedback_items').orderBy('order').get();
    if (snap.docs.isEmpty) return ByHanshiSeed.feedbackGallery;
    return snap.docs
        .map((d) => FeedbackItem.fromJson({'id': d.id, ...d.data()}))
        .toList();
  }

  @override
  Future<CmsPage?> fetchCmsPage(String slug) async {
    final doc = await _db.collection('pages').doc(slug).get();
    if (!doc.exists || doc.data() == null) return ByHanshiSeed.cmsPages[slug];
    return CmsPage.fromJson({'slug': doc.id, ...doc.data()!});
  }

  @override
  Future<CouponModel?> validateCoupon(String code, int subtotalInr) async {
    final normalized = code.trim().toUpperCase();
    final doc = await _db.collection('coupons').doc(normalized).get();
    if (!doc.exists || doc.data() == null) return null;
    final data = doc.data()!;
    return CouponModel(
      code: doc.id,
      description: data['description'] as String? ?? 'Promo applied',
      discountPercent: (data['discountPercent'] as num?)?.toInt() ?? 0,
      flatDiscountInr: (data['flatDiscountInr'] as num?)?.toInt() ?? 0,
      minOrderInr: (data['minOrderInr'] as num?)?.toInt() ?? 0,
      isActive: data['isActive'] as bool? ?? true,
    );
  }

  @override
  Future<UserProfile?> getCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final doc = await _db.collection('users').doc(user.uid).get();
    if (doc.exists && doc.data() != null) {
      return UserProfile.fromJson({'uid': user.uid, ...doc.data()!});
    }
    return UserProfile(
      uid: user.uid,
      phone: user.phoneNumber ?? '',
      isGuest: user.isAnonymous,
    );
  }

  @override
  Future<({String verificationId, String? demoOtp})> sendOtp(
      String phone) async {
    final e164 = phone.startsWith('+') ? phone : '+91${phone.replaceAll(RegExp(r'\D'), '')}';
    if (kIsWeb) {
      _webConfirmation = await _auth.signInWithPhoneNumber(e164);
      return (verificationId: _webConfirmation!.verificationId, demoOtp: null);
    }

    final completer = Completer<String>();
    await _auth.verifyPhoneNumber(
      phoneNumber: e164,
      verificationCompleted: (credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (e) {
        if (!completer.isCompleted) completer.completeError(e);
      },
      codeSent: (verificationId, _) {
        if (!completer.isCompleted) completer.complete(verificationId);
      },
      codeAutoRetrievalTimeout: (verificationId) {
        if (!completer.isCompleted) completer.complete(verificationId);
      },
    );
    final vid = await completer.future;
    return (verificationId: vid, demoOtp: null);
  }

  @override
  Future<UserProfile> verifyOtp({
    required String phone,
    required String verificationId,
    required String otp,
  }) async {
    UserCredential cred;
    if (kIsWeb && _webConfirmation != null) {
      cred = await _webConfirmation!.confirm(otp.trim());
    } else {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp.trim(),
      );
      cred = await _auth.signInWithCredential(credential);
    }

    final uid = cred.user!.uid;
    final ref = _db.collection('users').doc(uid);
    final snap = await ref.get();
    if (!snap.exists) {
      final profile = UserProfile(uid: uid, phone: phone);
      await ref.set(profile.toJson());
      return profile;
    }
    return UserProfile.fromJson({'uid': uid, ...snap.data()!});
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    await _db
        .collection('users')
        .doc(profile.uid)
        .set(profile.toJson(), SetOptions(merge: true));
    return profile;
  }

  @override
  Future<List<CartItem>> loadCart() async {
    final uid = _uid;
    if (uid == null) return [];
    final snap =
        await _db.collection('users').doc(uid).collection('cart').get();
    return snap.docs.map((d) => CartItem.fromJson(d.data())).toList();
  }

  @override
  Future<void> saveCart(List<CartItem> items) async {
    final uid = _uid;
    if (uid == null) return;
    final col = _db.collection('users').doc(uid).collection('cart');
    final existing = await col.get();
    final batch = _db.batch();
    for (final doc in existing.docs) {
      batch.delete(doc.reference);
    }
    for (final item in items) {
      batch.set(col.doc(item.key), item.toJson());
    }
    await batch.commit();
  }

  @override
  Future<Set<String>> loadFavourites() async {
    final uid = _uid;
    if (uid == null) return <String>{};
    final snap =
        await _db.collection('users').doc(uid).collection('favourites').get();
    return snap.docs.map((d) => d.id).toSet();
  }

  @override
  Future<void> saveFavourites(Set<String> slugs) async {
    final uid = _uid;
    if (uid == null) return;
    final col = _db.collection('users').doc(uid).collection('favourites');
    final existing = await col.get();
    final batch = _db.batch();
    for (final doc in existing.docs) {
      batch.delete(doc.reference);
    }
    for (final slug in slugs) {
      batch.set(col.doc(slug), {'slug': slug, 'savedAt': FieldValue.serverTimestamp()});
    }
    await batch.commit();
  }

  @override
  Future<String> createCartRecoveryLink({
    required String contact,
    required List<CartItem> items,
  }) async {
    final doc = await _db.collection('cart_recoveries').add({
      'contact': contact,
      'items': items.map((i) => i.toJson()).toList(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return doc.id;
  }

  @override
  Future<List<CartItem>> recoverCart(String token) async {
    final doc = await _db.collection('cart_recoveries').doc(token).get();
    if (!doc.exists || doc.data() == null) return [];
    final list = doc.data()!['items'] as List<dynamic>? ?? [];
    return list
        .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<AddressModel>> loadAddresses() async {
    final uid = _uid;
    if (uid == null) return [];
    final snap =
        await _db.collection('users').doc(uid).collection('addresses').get();
    return snap.docs
        .map((d) => AddressModel.fromJson({'id': d.id, ...d.data()}))
        .toList();
  }

  @override
  Future<List<AddressModel>> saveAddress(AddressModel address) async {
    final uid = _uid;
    if (uid == null) return [address];
    final col = _db.collection('users').doc(uid).collection('addresses');
    final docId = address.id.isEmpty ? col.doc().id : address.id;
    final saved = address.copyWith(id: docId);
    await col.doc(docId).set(saved.toJson());
    return loadAddresses();
  }

  @override
  Future<List<AddressModel>> deleteAddress(String addressId) async {
    final uid = _uid;
    if (uid == null) return [];
    await _db
        .collection('users')
        .doc(uid)
        .collection('addresses')
        .doc(addressId)
        .delete();
    return loadAddresses();
  }

  @override
  Future<List<OrderModel>> loadOrders() async {
    final uid = _uid;
    if (uid == null) return [];
    final snap = await _db
        .collection('orders')
        .where('userId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs
        .map((d) => OrderModel.fromJson({'id': d.id, ...d.data()}))
        .toList();
  }

  @override
  Future<OrderModel?> fetchOrder(String orderId) async {
    final doc = await _db.collection('orders').doc(orderId).get();
    if (!doc.exists || doc.data() == null) return null;
    return OrderModel.fromJson({'id': doc.id, ...doc.data()!});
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
    final subtotal = items.fold<int>(0, (acc, i) => acc + i.lineTotalInr);
    final shipping = subtotal >= BrandConstants.freeShippingThresholdInr
        ? 0
        : BrandConstants.standardShippingFeeInr;
    final total = max(0, subtotal - discountInr + shipping);
    final now = DateTime.now();
    final ref = _db.collection('orders').doc();
    final order = OrderModel(
      id: ref.id,
      orderNumber:
          'BH-${now.year}-${(1000 + Random().nextInt(8999)).toString()}',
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
    );

    await _db.runTransaction((tx) async {
      tx.set(ref, {
        ...order.toJson(),
        'userId': _uid ?? 'guest',
      });
      for (final item in items) {
        final prodRef = _db.collection('products').doc(item.productId);
        final prodSnap = await tx.get(prodRef);
        if (prodSnap.exists) {
          final curStock = (prodSnap.data()?['stock'] as num?)?.toInt() ?? 0;
          tx.update(prodRef, {'stock': max(0, curStock - item.quantity)});
        }
      }
    });
    return order;
  }

  @override
  Future<OrderModel> markOrderPaid(String orderId) async {
    await _db.collection('orders').doc(orderId).update({
      'paymentPaid': true,
      'status': OrderStatus.confirmed.name,
    });
    return (await fetchOrder(orderId))!;
  }

  @override
  Future<OrderModel> advanceMimicOrderStatus(String orderId) async {
    final current = (await fetchOrder(orderId))!;
    final next = switch (current.status) {
      OrderStatus.pending => OrderStatus.confirmed,
      OrderStatus.confirmed => OrderStatus.transit,
      OrderStatus.transit => OrderStatus.complete,
      _ => current.status,
    };
    await _db.collection('orders').doc(orderId).update({'status': next.name});
    return (await fetchOrder(orderId))!;
  }

  @override
  Future<void> submitBulkEnquiry(BulkEnquiry enquiry) async {
    await _db.collection('bulk_enquiries').add(enquiry.toJson());
  }
}
