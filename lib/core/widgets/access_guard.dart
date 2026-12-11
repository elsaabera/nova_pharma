import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/permissions.dart';
import '../services/permission_service.dart';
import '../../feature/admin/data/models/user_model.dart';

/// Widget that wraps a page and enforces permission requirements
class AccessGuard extends StatelessWidget {
  final UserModel? user;
  final String requiredPermission;
  final Widget child;
  final bool requireAdmin;
  final String? redirectTo;

  const AccessGuard({
    super.key,
    required this.user,
    required this.requiredPermission,
    required this.child,
    this.requireAdmin = false,
    this.redirectTo,
  });

  @override
  Widget build(BuildContext context) {
    // Check if user is authenticated
    if (user == null) {
      _showAccessDenied(
        context,
        'Authentication Required',
        'Please log in to access this page.',
      );
      _redirectToLogin(context);
      return const Scaffold(body: SizedBox.shrink());
    }

    // Check if user is active
    if (!user!.isActive) {
      _showAccessDenied(
        context,
        'Account Inactive',
        'Your account has been deactivated. Please contact an administrator.',
      );
      return const Scaffold(body: SizedBox.shrink());
    }

    // Check admin requirement
    if (requireAdmin && !user!.isAdmin) {
      _showAccessDenied(
        context,
        'Admin Access Required',
        'You do not have permission to access this page.',
      );
      _redirectToDashboard(context);
      return const Scaffold(body: SizedBox.shrink());
    }

    // Check specific permission
    if (!PermissionService.hasPermission(user!, requiredPermission)) {
      _showAccessDenied(
        context,
        'Access Denied',
        'You do not have permission to access this page.',
      );
      _redirectToDashboard(context);
      return const Scaffold(body: SizedBox.shrink());
    }

    // Access granted
    return child;
  }

  void _showAccessDenied(
    BuildContext context,
    String title,
    String message,
  ) {
    debugPrint('🚫 AccessGuard: Access denied - $title');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      _showDialog(context, title, message);
    });
  }

  void _showDialog(BuildContext context, String title, String message) {
    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _redirectToLogin(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      context.go('/login');
    });
  }

  void _redirectToDashboard(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      context.go(redirectTo ?? '/dashboard');
    });
  }
}

/// Helper function for admin-only pages
Widget adminGuard(BuildContext context, UserModel? user, Widget child) {
  return AccessGuard(
    user: user,
    requiredPermission: Permissions.canAccessAdmin,
    requireAdmin: true,
    child: child,
  );
}

/// Helper function for staff-only pages
Widget staffGuard(BuildContext context, UserModel? user, Widget child) {
  return AccessGuard(
    user: user,
    requiredPermission: Permissions.canCreateInvoice,
    child: child,
  );
}
