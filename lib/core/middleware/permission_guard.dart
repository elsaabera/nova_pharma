import 'package:flutter/foundation.dart';
import '../constants/permissions.dart';
import '../../feature/admin/data/models/user_model.dart';
import '../services/permission_service.dart';

/// Result of a permission check
enum PermissionCheckResult {
  /// User is allowed to access the resource
  granted,

  /// User is not authenticated
  notAuthenticated,

  /// User doesn't have the required permission
  permissionDenied,

  /// User role is not authorized
  roleNotAuthorized,

  /// Unknown error during permission check
  error,
}

/// Permission guard for controlling access to resources
class PermissionGuard {
  PermissionGuard._();

  /// Check if a user can access a resource
  static PermissionCheckResult checkAccess({
    required UserModel? user,
    required String requiredPermission,
    bool requireAdmin = false,
  }) {
    // Check if user is authenticated
    if (user == null) {
      debugPrint('🚫 PermissionGuard: User not authenticated');
      return PermissionCheckResult.notAuthenticated;
    }

    // Check if user is active
    if (!user.isActive) {
      debugPrint('🚫 PermissionGuard: User is not active - ${user.email}');
      return PermissionCheckResult.roleNotAuthorized;
    }

    // Check admin requirement
    if (requireAdmin && !user.isAdmin) {
      debugPrint(
        '🚫 PermissionGuard: Admin access required - ${user.email} has role ${user.role}',
      );
      return PermissionCheckResult.roleNotAuthorized;
    }

    // Check specific permission
    if (!PermissionService.hasPermission(user, requiredPermission)) {
      debugPrint(
        '🚫 PermissionGuard: Permission denied - ${user.email} missing $requiredPermission',
      );
      return PermissionCheckResult.permissionDenied;
    }

    debugPrint(
      '✅ PermissionGuard: Access granted - ${user.email} for $requiredPermission',
    );
    return PermissionCheckResult.granted;
  }

  /// Check if a user can access admin panel
  static PermissionCheckResult checkAdminAccess(UserModel? user) {
    return checkAccess(
      user: user,
      requiredPermission: Permissions.canAccessAdmin,
      requireAdmin: true,
    );
  }

  /// Check if a user can create an invoice
  static PermissionCheckResult checkInvoiceAccess(UserModel? user) {
    return checkAccess(
      user: user,
      requiredPermission: Permissions.canCreateInvoice,
    );
  }

  /// Check if a user can manage returns
  static PermissionCheckResult checkReturnAccess(UserModel? user) {
    return checkAccess(
      user: user,
      requiredPermission: Permissions.canCreateReturn,
    );
  }

  /// Check if a user can approve returns
  static PermissionCheckResult checkReturnApprovalAccess(UserModel? user) {
    return checkAccess(
      user: user,
      requiredPermission: Permissions.canApproveReturn,
      requireAdmin: true,
    );
  }

  /// Check if a user can manage discounts
  static PermissionCheckResult checkDiscountAccess(UserModel? user) {
    return checkAccess(
      user: user,
      requiredPermission: Permissions.canManageDiscounts,
    );
  }

  /// Check if a user can manage inventory
  static PermissionCheckResult checkInventoryAccess(UserModel? user) {
    return checkAccess(
      user: user,
      requiredPermission: Permissions.canManageInventory,
    );
  }

  /// Get user-friendly error message for permission denial
  static String getErrorMessage(PermissionCheckResult result) {
    switch (result) {
      case PermissionCheckResult.granted:
        return 'Access granted';

      case PermissionCheckResult.notAuthenticated:
        return 'You must be logged in to access this resource';

      case PermissionCheckResult.permissionDenied:
        return 'You do not have permission to access this resource';

      case PermissionCheckResult.roleNotAuthorized:
        return 'Your role does not have access to this resource';

      case PermissionCheckResult.error:
        return 'An error occurred while checking permissions';
    }
  }
}
