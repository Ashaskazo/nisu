import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:byhanshi/app/app.dart';
import 'package:byhanshi/data/models/store_models.dart';
import 'package:byhanshi/data/repositories/local_mimic_repositories.dart';
import 'package:byhanshi/data/seed/byhanshi_seed.dart';
import 'package:byhanshi/state/store_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Homepage renders ByHanshi brand, collections, products, and footer',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const ByHanshiApp(),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('ByHanshi'), findsWidgets);
    expect(find.text('Her Home Her Way'), findsOneWidget);
    expect(find.text('Mighty Mugs'), findsWidgets);
    expect(find.text('New Collection'), findsOneWidget);
    expect(find.text('Cute Cat Family Ceramic Showpiece'), findsOneWidget);
    expect(find.text('Stock left: 6'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('© 2026, ByHanshi.'),
      500,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('The ByHanshi Love ❤️'), findsOneWidget);
    expect(find.text('STAY CONNECTED'), findsOneWidget);
    expect(find.text('© 2026, ByHanshi.'), findsOneWidget);
  });

  testWidgets('Tapping Add to cart increments bag count and shows toast',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const ByHanshiApp(),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    final addButton = find.text('Add to cart').first;
    await tester.scrollUntilVisible(
      addButton,
      400,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(addButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 900));

    expect(find.text('1'), findsWidgets);
    expect(
      find.textContaining('to your bag.'),
      findsOneWidget,
    );
  });

  testWidgets('Mobile viewport (375x812) renders cleanly without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const ByHanshiApp(),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('ByHanshi'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('© 2026, ByHanshi.'),
      400,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    expect(find.text('© 2026, ByHanshi.'), findsOneWidget);
  });

  test('LocalMimic repository handles OTP login, cart, coupon, and order placement',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final repo = LocalMimicStoreRepository(prefs);

    // 1. Send & verify OTP
    final otpRes = await repo.sendOtp('9014551125');
    expect(otpRes.demoOtp, isNotNull);
    final user = await repo.verifyOtp(
      phone: '9014551125',
      verificationId: otpRes.verificationId,
      otp: otpRes.demoOtp!,
    );
    expect(user.phone, '9014551125');

    // 2. Validate coupon
    final coupon = await repo.validateCoupon('HANSHI10', 1000);
    expect(coupon, isNotNull);
    expect(coupon!.calculateDiscount(1000), 100);

    // 3. Place order and confirm stock decrement
    final productsBefore = await repo.fetchProducts();
    final catShowpiece = productsBefore.firstWhere(
      (p) => p.slug == 'cute-cat-family-ceramic-showpiece',
    );
    expect(catShowpiece.stock, 6);

    final order = await repo.createOrder(
      items: [
        CartItem(
          productId: catShowpiece.id,
          slug: catShowpiece.slug,
          title: catShowpiece.title,
          categoryName: catShowpiece.categoryName,
          imagePath: catShowpiece.primaryImage,
          unitPriceInr: catShowpiece.priceInr,
          quantity: 2,
          maxStock: catShowpiece.stock,
        ),
      ],
      shippingAddress: ByHanshiSeed.demoAddresses.first,
      paymentMethod: 'UPI (PhonePe / GPay / Paytm)',
      markPaidImmediately: false,
      couponCode: 'HANSHI10',
      discountInr: 140,
    );

    expect(order.subtotalInr, 1398);
    expect(order.shippingInr, 0);
    expect(order.totalInr, 1258);
    expect(order.paymentPaid, false);

    final paidOrder = await repo.markOrderPaid(order.id);
    expect(paidOrder.paymentPaid, true);

    final productsAfter = await repo.fetchProducts();
    final catAfter = productsAfter.firstWhere(
      (p) => p.slug == 'cute-cat-family-ceramic-showpiece',
    );
    expect(catAfter.stock, 4);
  });
}
