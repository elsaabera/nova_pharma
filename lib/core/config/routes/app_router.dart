import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../feature/auth/presentation/pages/login_page.dart';
import '../../../feature/auth/presentation/pages/sign_up_page.dart';
import '../../../feature/pos/presentation/pages/dashboard_page.dart';
import '../../../feature/pos/presentation/pages/sales_pos_page.dart';
import '../../../feature/admin/presentation/pages/admin_dashboard.dart';
import '../../../feature/admin/presentation/pages/admin_inventory_page.dart';
import '../../../feature/customer/presentation/pages/customer_shop_page.dart';
import '../../../feature/admin/presentation/pages/settings_page.dart';
import '../../../feature/admin/data/models/user_model.dart';
import '../../services/branch_service.dart';

abstract class AppRouter {
  static const String kLogin = '/login';
  static const String kSignUp = '/signUp';
  static const String kDashboard = '/dashboard';
  static const String kSalesPos = '/salesPos';
  static const String kAdminDashboard = '/adminDashboard';
  static const String kAdminInventory = '/adminInventory';
  static const String kCustomerShop = '/customerShop';
  static const String kSettings = '/settings';

  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Cache for user roles to avoid repeated Firestore calls.
  // Entries expire after [_roleCacheTtl] so admin-side role changes
  // take effect without requiring a logout.
  static const Duration _roleCacheTtl = Duration(minutes: 5);
  static final Map<String, ({String role, DateTime fetchedAt})> _roleCache = {};

  // Helper method to get user role from Firestore
  static Future<String> _getUserRole(String uid) async {
    // Return cached role if still fresh
    final cached = _roleCache[uid];
    if (cached != null &&
        DateTime.now().difference(cached.fetchedAt) < _roleCacheTtl) {
      debugPrint('🔄 AppRouter: Using cached role for $uid: ${cached.role}');
      return cached.role;
    }

    try {
      debugPrint('📡 AppRouter: Fetching role from Firestore for $uid');
      final userDoc = await _firestore.collection('users').doc(uid).get();

      debugPrint('📄 AppRouter: Document exists: ${userDoc.exists}');

      if (userDoc.exists) {
        final data = userDoc.data();
        debugPrint('📄 AppRouter: Full document data: $data');

        final role = data?['role'];
        debugPrint(
          '📄 AppRouter: Role field value: $role (type: ${role.runtimeType})',
        );

        final finalRole = role?.toString().toLowerCase() ?? 'user';
        _roleCache[uid] = (role: finalRole, fetchedAt: DateTime.now());
        debugPrint('✅ AppRouter: Role fetched and cached: $finalRole');
        return finalRole;
      }

      debugPrint('⚠️ AppRouter: User doc not found, defaulting to user');
      _roleCache[uid] = (role: 'user', fetchedAt: DateTime.now());
      return 'user'; // Default to user if not found
    } catch (e) {
      debugPrint('❌ AppRouter: Error fetching role: $e');
      return cached?.role ?? 'user'; // Return cached or default
    }
  }

  // Clear cache on logout
  static void clearRoleCache() {
    _roleCache.clear();
    BranchService().onLogout();
    debugPrint('🗑️ AppRouter: Role cache cleared, branch service reset');
  }

  // Helper method to fetch user with role from Firestore
  static Future<UserModel?> _getUserWithRole(String uid) async {
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists) {
        final data = userDoc.data();
        return UserModel.fromJson({...?data, 'uid': uid});
      }
      return null;
    } catch (e) {
      debugPrint('❌ AppRouter: Error fetching user: $e');
      return null;
    }
  }

  static final router = GoRouter(
    initialLocation: kLogin,
    routes: [
      GoRoute(path: kLogin, builder: (context, state) => const LoginPage()),
      GoRoute(path: kSignUp, builder: (context, state) => const SignUpPage()),
      GoRoute(
        path: kDashboard,
        builder: (context, state) => const PharmacyDashboard(),
      ),
      GoRoute(path: kSalesPos, builder: (context, state) => SalesPOSPage()),
      GoRoute(
        path: kAdminDashboard,
        builder: (context, state) => const AdminDashboard(),
        redirect: (context, state) async {
          final user = FirebaseAuth.instance.currentUser;
          if (user == null) return kLogin;

          final userModel = await _getUserWithRole(user.uid);
          if (userModel != null && userModel.isAdmin) {
            return null; // Allow access
          }

          debugPrint(
            '🚫 AppRouter: Access denied to AdminDashboard for ${user.email}',
          );
          return kDashboard; // Redirect to dashboard
        },
      ),
      GoRoute(
        path: kAdminInventory,
        builder: (context, state) => AdminInventoryPage(),
        redirect: (context, state) async {
          final user = FirebaseAuth.instance.currentUser;
          if (user == null) return kLogin;

          final userModel = await _getUserWithRole(user.uid);
          if (userModel != null && userModel.isAdmin) {
            return null; // Allow access
          }

          debugPrint(
            '🚫 AppRouter: Access denied to AdminInventory for ${user.email}',
          );
          return kDashboard; // Redirect to dashboard
        },
      ),
      GoRoute(
        path: kCustomerShop,
        builder: (context, state) => const CustomerShopPage(),
      ),
      GoRoute(
        path: kSettings,
        builder: (context, state) => const SettingsPage(),
        redirect: (context, state) async {
          final user = FirebaseAuth.instance.currentUser;
          if (user == null) return kLogin;

          final userModel = await _getUserWithRole(user.uid);
          if (userModel != null && userModel.isAdmin) {
            return null; // Allow access
          }

          debugPrint(
            '🚫 AppRouter: Access denied to Settings for ${user.email}',
          );
          return kDashboard; // Redirect to dashboard
        },
      ),
    ],
    redirect: (context, state) async {
      // Get current user from Firebase
      final user = FirebaseAuth.instance.currentUser;
      final loggingIn =
          state.matchedLocation == kLogin || state.matchedLocation == kSignUp;

      debugPrint(
        '🔀 AppRouter: Redirect check - Location: ${state.matchedLocation}, User: ${user?.uid}',
      );

      // If no user and trying to access app, redirect to login
      if (user == null) {
        debugPrint('🔀 AppRouter: No user, redirecting to login');
        return loggingIn ? null : kLogin;
      }

      // If user is logged in and on login/signup page, redirect based on role
      if (loggingIn) {
        final userRole = await _getUserRole(user.uid);
        debugPrint(
          '🔀 AppRouter: On login page with role: "$userRole", redirecting...',
        );

        // Initialize branch context after login
        await BranchService().initialize();
        debugPrint('✅ AppRouter: BranchService initialized');

        final roleLower = userRole.toLowerCase();

        if (roleLower == 'admin') {
          debugPrint('✅ AppRouter: Redirecting to Admin Dashboard');
          return kAdminDashboard;
        } else if (roleLower == 'customer') {
          debugPrint('✅ AppRouter: Redirecting to Customer Shop');
          return kCustomerShop;
        } else {
          debugPrint('✅ AppRouter: Redirecting to User Dashboard');
          return kDashboard;
        }
      }

      // User is logged in and not on login page - allow navigation
      debugPrint('🔀 AppRouter: User logged in, allowing navigation');
      return null;
    },
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
