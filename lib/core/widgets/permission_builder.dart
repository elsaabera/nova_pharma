import 'package:flutter/material.dart';
import '../constants/permissions.dart';
import '../services/permission_service.dart';
import '../../feature/admin/data/models/user_model.dart';

/// Widget that conditionally renders based on user permissions
class PermissionBuilder extends StatelessWidget {
  final UserModel user;
  final String permission;
  final Widget child;
  final Widget? fallback;
  final bool requireAll;

  const PermissionBuilder({
    super.key,
    required this.user,
    required this.permission,
    required this.child,
    this.fallback,
    this.requireAll = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasPermission =
        PermissionService.hasPermission(user, permission);

    if (hasPermission) {
      return child;
    }

    return fallback ?? const SizedBox.shrink();
  }
}

/// Widget that conditionally renders based on multiple permissions
class MultiPermissionBuilder extends StatelessWidget {
  final UserModel user;
  final List<String> permissions;
  final Widget child;
  final Widget? fallback;
  /// If true, requires all permissions. If false, requires any permission.
  final bool requireAll;

  const MultiPermissionBuilder({
    super.key,
    required this.user,
    required this.permissions,
    required this.child,
    this.fallback,
    this.requireAll = true,
  });

  @override
  Widget build(BuildContext context) {
    final hasPermission = requireAll
        ? PermissionService.hasAllPermissions(user, permissions)
        : PermissionService.hasAnyPermission(user, permissions);

    if (hasPermission) {
      return child;
    }

    return fallback ?? const SizedBox.shrink();
  }
}

/// Widget for admin-only content
class AdminOnly extends StatelessWidget {
  final UserModel user;
  final Widget child;
  final Widget? fallback;

  const AdminOnly({
    super.key,
    required this.user,
    required this.child,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    if (user.isAdmin) {
      return child;
    }

    return fallback ?? const SizedBox.shrink();
  }
}

/// Widget for staff-only content (admin or user role)
class StaffOnly extends StatelessWidget {
  final UserModel user;
  final Widget child;
  final Widget? fallback;

  const StaffOnly({
    super.key,
    required this.user,
    required this.child,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    if (user.isAdmin || user.isEmployee) {
      return child;
    }

    return fallback ?? const SizedBox.shrink();
  }
}

/// Widget for role-based conditional rendering
class RoleBasedWidget extends StatelessWidget {
  final UserModel user;
  final Map<String, Widget> roleWidgets;
  final Widget? defaultWidget;

  const RoleBasedWidget({
    super.key,
    required this.user,
    required this.roleWidgets,
    this.defaultWidget,
  });

  @override
  Widget build(BuildContext context) {
    final role = user.role.toLowerCase();
    return roleWidgets[role] ?? defaultWidget ?? const SizedBox.shrink();
  }
}

/// Extension for easier permission checking on widgets
extension PermissionExtension on UserModel {
  /// Check if user has a specific permission
  bool hasPermission(String permission) =>
      PermissionService.hasPermission(this, permission);

  /// Check if user has any of the permissions
  bool hasAnyPermission(List<String> permissions) =>
      PermissionService.hasAnyPermission(this, permissions);

  /// Check if user has all of the permissions
  bool hasAllPermissions(List<String> permissions) =>
      PermissionService.hasAllPermissions(this, permissions);
}
