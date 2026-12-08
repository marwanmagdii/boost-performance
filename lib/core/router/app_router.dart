import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/book_service/screens/book_service_screen.dart';
import '../../features/documents/screens/document_form_screen.dart';
import '../../features/documents/screens/documents_screen.dart';
import '../../features/garage/screens/car_form_screen.dart';
import '../../features/garage/screens/garage_screen.dart';
import '../../features/garage/screens/past_service_screen.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/invoices/screens/invoice_detail_screen.dart';
import '../../features/invoices/screens/invoices_screen.dart';
import '../../features/news/screens/news_detail_screen.dart';
import '../../features/news/screens/news_screen.dart';
import '../../features/notifications/screens/notifications_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/rewards/screens/rewards_screen.dart';
import '../../features/shop/screens/cart_screen.dart';
import '../../features/shop/screens/checkout_screen.dart';
import '../../features/shop/screens/product_detail_screen.dart';
import '../../features/shop/screens/shop_screen.dart';
import '../tokens/app_tokens.dart';
import 'app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// Shared-axis horizontal slide + fade (300 ms) that respects RTL reading direction
/// and replaces motion with a simple fade when MediaQuery.disableAnimations is true.
CustomTransitionPage<T> _sharedAxisPage<T>({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    transitionDuration: AppDurations.page,
    reverseTransitionDuration: AppDurations.page,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.disableAnimationsOf(context)) {
        return FadeTransition(opacity: animation, child: child);
      }
      final isRtl = Directionality.of(context) == TextDirection.rtl;
      final beginOffset = Offset(isRtl ? -0.08 : 0.08, 0);
      final slide = Tween<Offset>(begin: beginOffset, end: Offset.zero).animate(
        CurvedAnimation(parent: animation, curve: AppCurves.enter, reverseCurve: AppCurves.leave),
      );
      final fade = CurvedAnimation(parent: animation, curve: AppCurves.enter);
      return FadeTransition(
        opacity: fade,
        child: SlideTransition(position: slide, child: child),
      );
    },
  );
}

/// Fade-only page transition for Product Detail so the Hero artwork owns spatial continuity.
CustomTransitionPage<T> _heroFadePage<T>({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    transitionDuration: AppDurations.page,
    reverseTransitionDuration: AppDurations.page,
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: AppCurves.enter),
        child: child,
      );
    },
  );
}

GoRouter createAppRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/garage',
                builder: (context, state) => const GarageScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/shop',
                builder: (context, state) => const ShopScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/rewards',
                builder: (context, state) => const RewardsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),

      // Full-screen routes (Bottom Nav hidden here as specified)
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/notifications',
        pageBuilder: (context, state) => _sharedAxisPage(
          state: state,
          child: const NotificationsScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/garage/car/new',
        pageBuilder: (context, state) => _sharedAxisPage(
          state: state,
          child: const CarFormScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/garage/car/:id',
        pageBuilder: (context, state) => _sharedAxisPage(
          state: state,
          child: CarFormScreen(carId: state.pathParameters['id']),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/garage/past-service/:carId',
        pageBuilder: (context, state) => _sharedAxisPage(
          state: state,
          child: PastServiceScreen(carId: state.pathParameters['carId']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/book-service',
        pageBuilder: (context, state) => _sharedAxisPage(
          state: state,
          child: const BookServiceScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/shop/product/:id',
        pageBuilder: (context, state) => _heroFadePage(
          state: state,
          child: ProductDetailScreen(productId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/shop/cart',
        pageBuilder: (context, state) => _sharedAxisPage(
          state: state,
          child: const CartScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/shop/checkout',
        pageBuilder: (context, state) => _sharedAxisPage(
          state: state,
          child: const CheckoutScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/invoices',
        pageBuilder: (context, state) => _sharedAxisPage(
          state: state,
          child: const InvoicesScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/invoices/:id',
        pageBuilder: (context, state) => _sharedAxisPage(
          state: state,
          child: InvoiceDetailScreen(invoiceId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/documents',
        pageBuilder: (context, state) => _sharedAxisPage(
          state: state,
          child: const DocumentsScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/documents/new',
        pageBuilder: (context, state) => _sharedAxisPage(
          state: state,
          child: const DocumentFormScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/documents/:id',
        pageBuilder: (context, state) => _sharedAxisPage(
          state: state,
          child: DocumentFormScreen(docId: state.pathParameters['id']),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/news',
        pageBuilder: (context, state) => _sharedAxisPage(
          state: state,
          child: const NewsScreen(),
        ),
      ),
      GoRoute(
        parentNavigatorKey: _rootNavigatorKey,
        path: '/news/:id',
        pageBuilder: (context, state) => _sharedAxisPage(
          state: state,
          child: NewsDetailScreen(articleId: state.pathParameters['id']!),
        ),
      ),
    ],
  );
}
