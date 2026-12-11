/// Permission constants for role-based access control
class Permissions {
  Permissions._();

  // User Management Permissions
  static const String canManageUsers = 'can_manage_users';
  static const String canCreateUser = 'can_create_user';
  static const String canEditUser = 'can_edit_user';
  static const String canDeleteUser = 'can_delete_user';
  static const String canViewUsers = 'can_view_users';

  // Invoice Permissions
  static const String canCreateInvoice = 'can_create_invoice';
  static const String canViewInvoice = 'can_view_invoice';
  static const String canEditInvoice = 'can_edit_invoice';
  static const String canDeleteInvoice = 'can_delete_invoice';

  // Return/Refund Permissions
  static const String canCreateReturn = 'can_create_return';
  static const String canApproveReturn = 'can_approve_return';
  static const String canRejectReturn = 'can_reject_return';
  static const String canProcessReturn = 'can_process_return';
  static const String canViewReturns = 'can_view_returns';

  // Product Permissions
  static const String canManageProducts = 'can_manage_products';
  static const String canCreateProduct = 'can_create_product';
  static const String canEditProduct = 'can_edit_product';
  static const String canDeleteProduct = 'can_delete_product';
  static const String canViewProducts = 'can_view_products';

  // Inventory Permissions
  static const String canManageInventory = 'can_manage_inventory';
  static const String canManageBatches = 'can_manage_batches';
  static const String canManageSuppliers = 'can_manage_suppliers';
  static const String canManageCategories = 'can_manage_categories';

  // Discount Permissions
  static const String canManageDiscounts = 'can_manage_discounts';
  static const String canCreateDiscount = 'can_create_discount';
  static const String canEditDiscount = 'can_edit_discount';
  static const String canDeleteDiscount = 'can_delete_discount';
  static const String canApplyDiscount = 'can_apply_discount';

  // Analytics Permissions
  static const String canViewAnalytics = 'can_view_analytics';
  static const String canExportReports = 'can_export_reports';

  // Settings Permissions
  static const String canManageSettings = 'can_manage_settings';
  static const String canViewAuditLog = 'can_view_audit_log';

  // Admin Permissions
  static const String canAccessAdmin = 'can_access_admin';
  static const String canManageRoles = 'can_manage_roles';

  // Default permission sets by role
  static const List<String> adminPermissions = [
    canManageUsers,
    canCreateUser,
    canEditUser,
    canDeleteUser,
    canViewUsers,
    canCreateInvoice,
    canViewInvoice,
    canEditInvoice,
    canDeleteInvoice,
    canCreateReturn,
    canApproveReturn,
    canRejectReturn,
    canProcessReturn,
    canViewReturns,
    canManageProducts,
    canCreateProduct,
    canEditProduct,
    canDeleteProduct,
    canViewProducts,
    canManageInventory,
    canManageBatches,
    canManageSuppliers,
    canManageCategories,
    canManageDiscounts,
    canCreateDiscount,
    canEditDiscount,
    canDeleteDiscount,
    canApplyDiscount,
    canViewAnalytics,
    canExportReports,
    canManageSettings,
    canViewAuditLog,
    canAccessAdmin,
    canManageRoles,
  ];

  static const List<String> staffPermissions = [
    canCreateInvoice,
    canViewInvoice,
    canCreateReturn,
    canViewReturns,
    canViewProducts,
    canManageInventory,
    canManageBatches,
    canManageSuppliers,
    canManageCategories,
    canApplyDiscount,
    canViewAnalytics,
  ];

  static const List<String> customerPermissions = [
    canViewProducts,
  ];
}
