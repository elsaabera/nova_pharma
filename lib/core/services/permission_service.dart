import 'package:flutter/foundation.dart';
import '../constants/permissions.dart';
import '../../feature/admin/data/models/user_model.dart';

/// Service for checking user permissions
class PermissionService {
  PermissionService._();

  static final Map<String, List<String>> _permissionCache = {};

  /// Get permissions for a user based on their role
  static List<String> getPermissionsForRole(String role) {
    final normalizedRole = role.toLowerCase();

    // Check cache first
    if (_permissionCache.containsKey(normalizedRole)) {
      return _permissionCache[normalizedRole]!;
    }

    List<String> permissions;

    switch (normalizedRole) {
      case 'admin':
        permissions = Permissions.adminPermissions;
        break;
      case 'user':
      case 'staff':
        permissions = Permissions.staffPermissions;
        break;
      case 'customer':
        permissions = Permissions.customerPermissions;
        break;
      default:
        permissions = Permissions.customerPermissions;
    }

    // Cache the permissions
    _permissionCache[normalizedRole] = permissions;
    return permissions;
  }

  /// Check if a user has a specific permission
  static bool hasPermission(UserModel user, String permission) {
    final permissions = user.permissions ?? getPermissionsForRole(user.role);
    return permissions.contains(permission);
  }

  /// Check if a user has any of the specified permissions
  static bool hasAnyPermission(UserModel user, List<String> permissions) {
    final userPermissions =
        user.permissions ?? getPermissionsForRole(user.role);
    return permissions.any((permission) => userPermissions.contains(permission));
  }

  /// Check if a user has all of the specified permissions
  static bool hasAllPermissions(UserModel user, List<String> permissions) {
    final userPermissions =
        user.permissions ?? getPermissionsForRole(user.role);
    return permissions.every((permission) => userPermissions.contains(permission));
  }

  /// Get user-friendly name for a permission
  static String getPermissionLabel(String permission) {
    final labels = {
      Permissions.canManageUsers: 'Manage Users',
      Permissions.canCreateUser: 'Create User',
      Permissions.canEditUser: 'Edit User',
      Permissions.canDeleteUser: 'Delete User',
      Permissions.canViewUsers: 'View Users',
      Permissions.canCreateInvoice: 'Create Invoice',
      Permissions.canViewInvoice: 'View Invoice',
      Permissions.canEditInvoice: 'Edit Invoice',
      Permissions.canDeleteInvoice: 'Delete Invoice',
      Permissions.canCreateReturn: 'Create Return',
      Permissions.canApproveReturn: 'Approve Return',
      Permissions.canRejectReturn: 'Reject Return',
      Permissions.canProcessReturn: 'Process Return',
      Permissions.canViewReturns: 'View Returns',
      Permissions.canManageProducts: 'Manage Products',
      Permissions.canCreateProduct: 'Create Product',
      Permissions.canEditProduct: 'Edit Product',
      Permissions.canDeleteProduct: 'Delete Product',
      Permissions.canViewProducts: 'View Products',
      Permissions.canManageInventory: 'Manage Inventory',
      Permissions.canManageBatches: 'Manage Batches',
      Permissions.canManageSuppliers: 'Manage Suppliers',
      Permissions.canManageCategories: 'Manage Categories',
      Permissions.canManageDiscounts: 'Manage Discounts',
      Permissions.canCreateDiscount: 'Create Discount',
      Permissions.canEditDiscount: 'Edit Discount',
      Permissions.canDeleteDiscount: 'Delete Discount',
      Permissions.canApplyDiscount: 'Apply Discount',
      Permissions.canViewAnalytics: 'View Analytics',
      Permissions.canExportReports: 'Export Reports',
      Permissions.canManageSettings: 'Manage Settings',
      Permissions.canViewAuditLog: 'View Audit Log',
      Permissions.canAccessAdmin: 'Access Admin Panel',
      Permissions.canManageRoles: 'Manage Roles',
    };
    return labels[permission] ?? permission;
  }

  /// Clear the permission cache
  static void clearCache() {
    _permissionCache.clear();
    debugPrint('🗑️ PermissionService: Cache cleared');
  }
}
