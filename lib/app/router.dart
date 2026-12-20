import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/widgets/storefront_shell.dart';
import '../features/account/account_page.dart';
import '../features/account/order_detail_page.dart';
import '../features/auth/login_page.dart';
import '../features/bag/bag_page.dart';
import '../features/bag/cart_recovery_page.dart';
import '../features/bulk_orders/bulk_orders_page.dart';
import '../features/checkout/checkout_page.dart';
import '../features/favourites/favourites_page.dart';
import '../features/home/home_page.dart';
import '../features/pages/cms_page.dart';
import '../features/product_detail/product_detail_page.dart';
import '../features/shop/shop_page.dart';

Page<void> _editorialPage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    transitionDuration: const Duration(milliseconds: 380),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;
      const curve = Cubic(0.22, 1.0, 0.36, 1.0);
      final curved = CurvedAnimation(parent: animation, curve: curve);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.015, 0.012),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

final GoRouter byHanshiRouter = GoRouter(
  initialLocation: '/',
  routes: [
    ShellRoute(
      builder: (context, state, child) => StorefrontShell(
        currentPath: state.uri.path,
        child: child,
      ),
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: (context, state) =>
              _editorialPage(state, const HomePage()),
        ),
        GoRoute(
          path: '/shop',
          pageBuilder: (context, state) => _editorialPage(
            state,
            ShopPage(
              initialCategory: state.uri.queryParameters['category'],
              initialQuery: state.uri.queryParameters['q'],
              initialSort: state.uri.queryParameters['sort'],
            ),
          ),
        ),
        GoRoute(
          path: '/products/:slug',
          pageBuilder: (context, state) => _editorialPage(
            state,
            ProductDetailPage(slug: state.pathParameters['slug'] ?? ''),
          ),
        ),
        GoRoute(
          path: '/favourites',
          pageBuilder: (context, state) =>
              _editorialPage(state, const FavouritesPage()),
        ),
        GoRoute(
          path: '/bag',
          pageBuilder: (context, state) =>
              _editorialPage(state, const BagPage()),
        ),
        GoRoute(
          path: '/cart-recovery/:token',
          pageBuilder: (context, state) => _editorialPage(
            state,
            CartRecoveryPage(token: state.pathParameters['token'] ?? ''),
          ),
        ),
        GoRoute(
          path: '/checkout',
          pageBuilder: (context, state) =>
              _editorialPage(state, const CheckoutPage()),
        ),
        GoRoute(
          path: '/payment-launch/:orderId',
          pageBuilder: (context, state) => _editorialPage(
            state,
            PaymentLaunchPage(orderId: state.pathParameters['orderId'] ?? ''),
          ),
        ),
        GoRoute(
          path: '/login',
          pageBuilder: (context, state) =>
              _editorialPage(state, const LoginPage()),
        ),
        GoRoute(
          path: '/account',
          pageBuilder: (context, state) =>
              _editorialPage(state, const AccountPage()),
        ),
        GoRoute(
          path: '/orders/:orderId',
          pageBuilder: (context, state) => _editorialPage(
            state,
            OrderDetailPage(orderId: state.pathParameters['orderId'] ?? ''),
          ),
        ),
        GoRoute(
          path: '/bulk-orders',
          pageBuilder: (context, state) =>
              _editorialPage(state, const BulkOrdersPage()),
        ),
        GoRoute(
          path: '/pages/:slug',
          pageBuilder: (context, state) => _editorialPage(
            state,
            CmsPageView(slug: state.pathParameters['slug'] ?? 'our-story'),
          ),
        ),
      ],
    ),
  ],
);
