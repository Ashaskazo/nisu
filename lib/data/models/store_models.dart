import 'package:flutter/foundation.dart';

enum OrderStatus {
  pending,
  confirmed,
  transit,
  complete,
  cancelled;

  String get label => switch (this) {
        OrderStatus.pending => 'Order placed',
        OrderStatus.confirmed => 'Confirmed & packed',
        OrderStatus.transit => 'In transit',
        OrderStatus.complete => 'Delivered',
        OrderStatus.cancelled => 'Cancelled',
      };

  int get progressIndex => switch (this) {
        OrderStatus.pending => 0,
        OrderStatus.confirmed => 1,
        OrderStatus.transit => 2,
        OrderStatus.complete => 3,
        OrderStatus.cancelled => -1,
      };
}

@immutable
class HeroSlide {
  const HeroSlide({
    required this.id,
    required this.imagePath,
    required this.targetRoute,
    required this.ariaLabel,
    this.eyebrow = '',
    this.title = '',
  });

  final String id;
  final String imagePath;
  final String targetRoute;
  final String ariaLabel;
  final String eyebrow;
  final String title;

  Map<String, dynamic> toJson() => {
        'id': id,
        'imagePath': imagePath,
        'targetRoute': targetRoute,
        'ariaLabel': ariaLabel,
        'eyebrow': eyebrow,
        'title': title,
      };

  factory HeroSlide.fromJson(Map<String, dynamic> json) => HeroSlide(
        id: json['id'] as String? ?? '',
        imagePath: json['imagePath'] as String? ?? '',
        targetRoute: json['targetRoute'] as String? ?? '/shop',
        ariaLabel: json['ariaLabel'] as String? ?? 'Explore collection',
        eyebrow: json['eyebrow'] as String? ?? '',
        title: json['title'] as String? ?? '',
      );
}

@immutable
class CollectionModel {
  const CollectionModel({
    required this.id,
    required this.slug,
    required this.name,
    required this.imagePath,
    required this.sortOrder,
    this.description = '',
  });

  final String id;
  final String slug;
  final String name;
  final String imagePath;
  final int sortOrder;
  final String description;

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'name': name,
        'imagePath': imagePath,
        'sortOrder': sortOrder,
        'description': description,
      };

  factory CollectionModel.fromJson(Map<String, dynamic> json) =>
      CollectionModel(
        id: json['id'] as String? ?? '',
        slug: json['slug'] as String? ?? '',
        name: json['name'] as String? ?? '',
        imagePath: json['imagePath'] as String? ?? '',
        sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
        description: json['description'] as String? ?? '',
      );
}

@immutable
class ProductVariant {
  const ProductVariant({
    required this.id,
    required this.label,
    required this.priceInr,
    required this.stock,
    this.compareAtInr,
  });

  final String id;
  final String label;
  final int priceInr;
  final int stock;
  final int? compareAtInr;

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'priceInr': priceInr,
        'stock': stock,
        'compareAtInr': compareAtInr,
      };

  factory ProductVariant.fromJson(Map<String, dynamic> json) => ProductVariant(
        id: json['id'] as String? ?? '',
        label: json['label'] as String? ?? '',
        priceInr: (json['priceInr'] as num?)?.toInt() ?? 0,
        stock: (json['stock'] as num?)?.toInt() ?? 0,
        compareAtInr: (json['compareAtInr'] as num?)?.toInt(),
      );
}

@immutable
class ProductModel {
  const ProductModel({
    required this.id,
    required this.slug,
    required this.title,
    required this.categorySlug,
    required this.categoryName,
    required this.priceInr,
    required this.stock,
    required this.images,
    required this.description,
    this.compareAtInr,
    this.variants = const [],
    this.showStockLeft = false,
    this.isNewCollection = false,
    this.isUpcoming = false,
    this.careNotes =
        'Handcrafted ceramic piece. Hand wash gently with mild soap and avoid abrasive scrubbers. Microwave safe unless gold-rimmed.',
    this.shippingNotes =
        'Dispatched within 24–48 hours in double-cushioned protective packaging. Free shipping across India on orders ₹999 and above.',
    this.dimensions = 'Curated everyday proportions',
  });

  final String id;
  final String slug;
  final String title;
  final String categorySlug;
  final String categoryName;
  final int priceInr;
  final int? compareAtInr;
  final int stock;
  final List<String> images;
  final String description;
  final List<ProductVariant> variants;
  final bool showStockLeft;
  final bool isNewCollection;
  final bool isUpcoming;
  final String careNotes;
  final String shippingNotes;
  final String dimensions;

  String get primaryImage => images.isNotEmpty ? images.first : '';
  String? get alternateImage => images.length > 1 ? images[1] : null;
  bool get inStock => stock > 0;

  ProductModel copyWith({int? stock}) => ProductModel(
        id: id,
        slug: slug,
        title: title,
        categorySlug: categorySlug,
        categoryName: categoryName,
        priceInr: priceInr,
        compareAtInr: compareAtInr,
        stock: stock ?? this.stock,
        images: images,
        description: description,
        variants: variants,
        showStockLeft: showStockLeft,
        isNewCollection: isNewCollection,
        isUpcoming: isUpcoming,
        careNotes: careNotes,
        shippingNotes: shippingNotes,
        dimensions: dimensions,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'title': title,
        'categorySlug': categorySlug,
        'categoryName': categoryName,
        'priceInr': priceInr,
        'compareAtInr': compareAtInr,
        'stock': stock,
        'images': images,
        'description': description,
        'variants': variants.map((v) => v.toJson()).toList(),
        'showStockLeft': showStockLeft,
        'isNewCollection': isNewCollection,
        'isUpcoming': isUpcoming,
        'careNotes': careNotes,
        'shippingNotes': shippingNotes,
        'dimensions': dimensions,
      };

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
        id: json['id'] as String? ?? '',
        slug: json['slug'] as String? ?? '',
        title: json['title'] as String? ?? '',
        categorySlug: json['categorySlug'] as String? ?? '',
        categoryName: json['categoryName'] as String? ?? '',
        priceInr: (json['priceInr'] as num?)?.toInt() ?? 0,
        compareAtInr: (json['compareAtInr'] as num?)?.toInt(),
        stock: (json['stock'] as num?)?.toInt() ?? 0,
        images: (json['images'] as List<dynamic>? ?? [])
            .map((e) => e.toString())
            .toList(),
        description: json['description'] as String? ?? '',
        variants: (json['variants'] as List<dynamic>? ?? [])
            .map((e) => ProductVariant.fromJson(e as Map<String, dynamic>))
            .toList(),
        showStockLeft: json['showStockLeft'] as bool? ?? false,
        isNewCollection: json['isNewCollection'] as bool? ?? false,
        isUpcoming: json['isUpcoming'] as bool? ?? false,
        careNotes: json['careNotes'] as String? ?? '',
        shippingNotes: json['shippingNotes'] as String? ?? '',
        dimensions: json['dimensions'] as String? ?? '',
      );
}

@immutable
class FeedbackItem {
  const FeedbackItem({
    required this.id,
    required this.imagePath,
    required this.alt,
    required this.order,
  });

  final String id;
  final String imagePath;
  final String alt;
  final int order;

  Map<String, dynamic> toJson() => {
        'id': id,
        'imagePath': imagePath,
        'alt': alt,
        'order': order,
      };

  factory FeedbackItem.fromJson(Map<String, dynamic> json) => FeedbackItem(
        id: json['id'] as String? ?? '',
        imagePath: json['imagePath'] as String? ?? '',
        alt: json['alt'] as String? ?? '',
        order: (json['order'] as num?)?.toInt() ?? 0,
      );
}

@immutable
class CartItem {
  const CartItem({
    required this.productId,
    required this.slug,
    required this.title,
    required this.categoryName,
    required this.imagePath,
    required this.unitPriceInr,
    required this.quantity,
    required this.maxStock,
    this.variantId,
    this.variantLabel,
  });

  final String productId;
  final String slug;
  final String title;
  final String categoryName;
  final String imagePath;
  final int unitPriceInr;
  final int quantity;
  final int maxStock;
  final String? variantId;
  final String? variantLabel;

  String get key => variantId == null ? slug : '$slug::$variantId';
  int get lineTotalInr => unitPriceInr * quantity;

  CartItem copyWith({int? quantity}) => CartItem(
        productId: productId,
        slug: slug,
        title: title,
        categoryName: categoryName,
        imagePath: imagePath,
        unitPriceInr: unitPriceInr,
        quantity: quantity ?? this.quantity,
        maxStock: maxStock,
        variantId: variantId,
        variantLabel: variantLabel,
      );

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'slug': slug,
        'title': title,
        'categoryName': categoryName,
        'imagePath': imagePath,
        'unitPriceInr': unitPriceInr,
        'quantity': quantity,
        'maxStock': maxStock,
        'variantId': variantId,
        'variantLabel': variantLabel,
      };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
        productId: json['productId'] as String? ?? '',
        slug: json['slug'] as String? ?? '',
        title: json['title'] as String? ?? '',
        categoryName: json['categoryName'] as String? ?? '',
        imagePath: json['imagePath'] as String? ?? '',
        unitPriceInr: (json['unitPriceInr'] as num?)?.toInt() ?? 0,
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
        maxStock: (json['maxStock'] as num?)?.toInt() ?? 20,
        variantId: json['variantId'] as String?,
        variantLabel: json['variantLabel'] as String?,
      );
}

@immutable
class CouponModel {
  const CouponModel({
    required this.code,
    required this.description,
    this.discountPercent = 0,
    this.flatDiscountInr = 0,
    this.minOrderInr = 0,
    this.isActive = true,
  });

  final String code;
  final String description;
  final int discountPercent;
  final int flatDiscountInr;
  final int minOrderInr;
  final bool isActive;

  int calculateDiscount(int subtotalInr) {
    if (!isActive || subtotalInr < minOrderInr) return 0;
    if (discountPercent > 0) {
      return (subtotalInr * discountPercent / 100).round();
    }
    return flatDiscountInr.clamp(0, subtotalInr);
  }
}

@immutable
class AddressModel {
  const AddressModel({
    required this.id,
    required this.label,
    required this.fullName,
    required this.phone,
    required this.line1,
    required this.city,
    required this.state,
    required this.pincode,
    this.line2 = '',
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String fullName;
  final String phone;
  final String line1;
  final String line2;
  final String city;
  final String state;
  final String pincode;
  final bool isDefault;

  AddressModel copyWith({
    String? id,
    String? label,
    String? fullName,
    String? phone,
    String? line1,
    String? line2,
    String? city,
    String? state,
    String? pincode,
    bool? isDefault,
  }) =>
      AddressModel(
        id: id ?? this.id,
        label: label ?? this.label,
        fullName: fullName ?? this.fullName,
        phone: phone ?? this.phone,
        line1: line1 ?? this.line1,
        line2: line2 ?? this.line2,
        city: city ?? this.city,
        state: state ?? this.state,
        pincode: pincode ?? this.pincode,
        isDefault: isDefault ?? this.isDefault,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'fullName': fullName,
        'phone': phone,
        'line1': line1,
        'line2': line2,
        'city': city,
        'state': state,
        'pincode': pincode,
        'isDefault': isDefault,
      };

  factory AddressModel.fromJson(Map<String, dynamic> json) => AddressModel(
        id: json['id'] as String? ?? '',
        label: json['label'] as String? ?? 'Home',
        fullName: json['fullName'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        line1: json['line1'] as String? ?? '',
        line2: json['line2'] as String? ?? '',
        city: json['city'] as String? ?? '',
        state: json['state'] as String? ?? '',
        pincode: json['pincode'] as String? ?? '',
        isDefault: json['isDefault'] as bool? ?? false,
      );
}

@immutable
class OrderItem {
  const OrderItem({
    required this.productId,
    required this.slug,
    required this.title,
    required this.imagePath,
    required this.unitPriceInr,
    required this.quantity,
    this.variantLabel,
  });

  final String productId;
  final String slug;
  final String title;
  final String imagePath;
  final int unitPriceInr;
  final int quantity;
  final String? variantLabel;

  int get totalInr => unitPriceInr * quantity;

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'slug': slug,
        'title': title,
        'imagePath': imagePath,
        'unitPriceInr': unitPriceInr,
        'quantity': quantity,
        'variantLabel': variantLabel,
      };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        productId: json['productId'] as String? ?? '',
        slug: json['slug'] as String? ?? '',
        title: json['title'] as String? ?? '',
        imagePath: json['imagePath'] as String? ?? '',
        unitPriceInr: (json['unitPriceInr'] as num?)?.toInt() ?? 0,
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
        variantLabel: json['variantLabel'] as String?,
      );
}

@immutable
class ShipmentTracking {
  const ShipmentTracking({
    required this.carrier,
    required this.trackingNumber,
    required this.statusNote,
    required this.updatedAt,
  });

  final String carrier;
  final String trackingNumber;
  final String statusNote;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => {
        'carrier': carrier,
        'trackingNumber': trackingNumber,
        'statusNote': statusNote,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ShipmentTracking.fromJson(Map<String, dynamic> json) =>
      ShipmentTracking(
        carrier: json['carrier'] as String? ?? '',
        trackingNumber: json['trackingNumber'] as String? ?? '',
        statusNote: json['statusNote'] as String? ?? '',
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

@immutable
class OrderModel {
  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.createdAt,
    required this.status,
    required this.items,
    required this.subtotalInr,
    required this.discountInr,
    required this.shippingInr,
    required this.totalInr,
    required this.paymentMethod,
    required this.paymentPaid,
    required this.shippingAddress,
    this.couponCode,
    this.note = '',
    this.tracking = const [],
  });

  final String id;
  final String orderNumber;
  final DateTime createdAt;
  final OrderStatus status;
  final List<OrderItem> items;
  final int subtotalInr;
  final int discountInr;
  final int shippingInr;
  final int totalInr;
  final String paymentMethod;
  final bool paymentPaid;
  final AddressModel shippingAddress;
  final String? couponCode;
  final String note;
  final List<ShipmentTracking> tracking;

  OrderModel copyWith({
    OrderStatus? status,
    bool? paymentPaid,
    List<ShipmentTracking>? tracking,
  }) =>
      OrderModel(
        id: id,
        orderNumber: orderNumber,
        createdAt: createdAt,
        status: status ?? this.status,
        items: items,
        subtotalInr: subtotalInr,
        discountInr: discountInr,
        shippingInr: shippingInr,
        totalInr: totalInr,
        paymentMethod: paymentMethod,
        paymentPaid: paymentPaid ?? this.paymentPaid,
        shippingAddress: shippingAddress,
        couponCode: couponCode,
        note: note,
        tracking: tracking ?? this.tracking,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'orderNumber': orderNumber,
        'createdAt': createdAt.toIso8601String(),
        'status': status.name,
        'items': items.map((i) => i.toJson()).toList(),
        'subtotalInr': subtotalInr,
        'discountInr': discountInr,
        'shippingInr': shippingInr,
        'totalInr': totalInr,
        'paymentMethod': paymentMethod,
        'paymentPaid': paymentPaid,
        'shippingAddress': shippingAddress.toJson(),
        'couponCode': couponCode,
        'note': note,
        'tracking': tracking.map((t) => t.toJson()).toList(),
      };

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: json['id'] as String? ?? '',
        orderNumber: json['orderNumber'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        status: OrderStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => OrderStatus.pending,
        ),
        items: (json['items'] as List<dynamic>? ?? [])
            .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        subtotalInr: (json['subtotalInr'] as num?)?.toInt() ?? 0,
        discountInr: (json['discountInr'] as num?)?.toInt() ?? 0,
        shippingInr: (json['shippingInr'] as num?)?.toInt() ?? 0,
        totalInr: (json['totalInr'] as num?)?.toInt() ?? 0,
        paymentMethod: json['paymentMethod'] as String? ?? 'UPI',
        paymentPaid: json['paymentPaid'] as bool? ?? false,
        shippingAddress: AddressModel.fromJson(
          json['shippingAddress'] as Map<String, dynamic>? ?? const {},
        ),
        couponCode: json['couponCode'] as String?,
        note: json['note'] as String? ?? '',
        tracking: (json['tracking'] as List<dynamic>? ?? [])
            .map((e) => ShipmentTracking.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

@immutable
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.phone,
    this.name = '',
    this.email = '',
    this.isGuest = false,
  });

  final String uid;
  final String phone;
  final String name;
  final String email;
  final bool isGuest;

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    bool? isGuest,
  }) =>
      UserProfile(
        uid: uid,
        phone: phone ?? this.phone,
        name: name ?? this.name,
        email: email ?? this.email,
        isGuest: isGuest ?? this.isGuest,
      );

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'phone': phone,
        'name': name,
        'email': email,
        'isGuest': isGuest,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        uid: json['uid'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        isGuest: json['isGuest'] as bool? ?? false,
      );
}

@immutable
class BulkEnquiry {
  const BulkEnquiry({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.items,
    required this.createdAt,
    this.company = '',
    this.notes = '',
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String company;
  final String notes;
  final Map<String, int> items;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'phone': phone,
        'company': company,
        'notes': notes,
        'items': items,
        'createdAt': createdAt.toIso8601String(),
      };

  factory BulkEnquiry.fromJson(Map<String, dynamic> json) => BulkEnquiry(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        company: json['company'] as String? ?? '',
        notes: json['notes'] as String? ?? '',
        items: (json['items'] as Map<String, dynamic>? ?? {}).map(
          (k, v) => MapEntry(k, (v as num).toInt()),
        ),
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

@immutable
class CmsPage {
  const CmsPage({
    required this.slug,
    required this.eyebrow,
    required this.title,
    required this.content,
  });

  final String slug;
  final String eyebrow;
  final String title;
  final String content;

  Map<String, dynamic> toJson() => {
        'slug': slug,
        'eyebrow': eyebrow,
        'title': title,
        'content': content,
      };

  factory CmsPage.fromJson(Map<String, dynamic> json) => CmsPage(
        slug: json['slug'] as String? ?? '',
        eyebrow: json['eyebrow'] as String? ?? '',
        title: json['title'] as String? ?? '',
        content: json['content'] as String? ?? '',
      );
}
