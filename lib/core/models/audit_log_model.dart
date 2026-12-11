/// Type of action performed
enum AuditAction {
  create,
  update,
  delete,
  login,
  logout,
  approve,
  reject,
  view,
}

/// Resource type being audited
enum AuditResource {
  user,
  product,
  invoice,
  returnRequest,
  discount,
  batch,
  supplier,
  category,
  branch,
  prescription,
  commission,
  settings,
}

/// A single audit log entry
class AuditLogModel {
  final String id;
  final String userId;
  final String userEmail;
  final String? userName;
  final String userRole;
  final AuditAction action;
  final AuditResource resource;
  final String resourceId;
  final String? resourceName;
  final Map<String, dynamic>? before;
  final Map<String, dynamic>? after;
  final bool success;
  final String? errorMessage;
  final DateTime timestamp;

  const AuditLogModel({
    required this.id,
    required this.userId,
    required this.userEmail,
    this.userName,
    required this.userRole,
    required this.action,
    required this.resource,
    required this.resourceId,
    this.resourceName,
    this.before,
    this.after,
    this.success = true,
    this.errorMessage,
    required this.timestamp,
  });

  String get actionLabel {
    switch (action) {
      case AuditAction.create:
        return 'Created';
      case AuditAction.update:
        return 'Updated';
      case AuditAction.delete:
        return 'Deleted';
      case AuditAction.login:
        return 'Logged In';
      case AuditAction.logout:
        return 'Logged Out';
      case AuditAction.approve:
        return 'Approved';
      case AuditAction.reject:
        return 'Rejected';
      case AuditAction.view:
        return 'Viewed';
    }
  }

  String get resourceLabel {
    switch (resource) {
      case AuditResource.user:
        return 'User';
      case AuditResource.product:
        return 'Product';
      case AuditResource.invoice:
        return 'Invoice';
      case AuditResource.returnRequest:
        return 'Return';
      case AuditResource.discount:
        return 'Discount';
      case AuditResource.batch:
        return 'Batch';
      case AuditResource.supplier:
        return 'Supplier';
      case AuditResource.category:
        return 'Category';
      case AuditResource.branch:
        return 'Branch';
      case AuditResource.prescription:
        return 'Prescription';
      case AuditResource.commission:
        return 'Commission';
      case AuditResource.settings:
        return 'Settings';
    }
  }

  String get summary =>
      '$actionLabel $resourceLabel: ${resourceName ?? resourceId}';

  factory AuditLogModel.fromJson(Map<String, dynamic> json) {
    return AuditLogModel(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      userEmail: json['userEmail'] as String? ?? '',
      userName: json['userName'] as String?,
      userRole: json['userRole'] as String? ?? '',
      action: AuditAction.values.firstWhere(
        (a) => a.name == json['action'],
        orElse: () => AuditAction.view,
      ),
      resource: AuditResource.values.firstWhere(
        (r) => r.name == json['resource'],
        orElse: () => AuditResource.product,
      ),
      resourceId: json['resourceId'] as String? ?? '',
      resourceName: json['resourceName'] as String?,
      before: json['before'] as Map<String, dynamic>?,
      after: json['after'] as Map<String, dynamic>?,
      success: json['success'] as bool? ?? true,
      errorMessage: json['errorMessage'] as String?,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'userEmail': userEmail,
    'userName': userName,
    'userRole': userRole,
    'action': action.name,
    'resource': resource.name,
    'resourceId': resourceId,
    'resourceName': resourceName,
    'before': before,
    'after': after,
    'success': success,
    'errorMessage': errorMessage,
    'timestamp': timestamp.toIso8601String(),
  };
}
