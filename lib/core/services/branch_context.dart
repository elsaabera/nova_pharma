import 'package:flutter/foundation.dart';
import '../../feature/admin/data/models/branch_model.dart';

/// Singleton service that holds the current branch context for the session.
/// This is used to filter all data queries by the selected branch.
class BranchContext {
  BranchContext._();

  static final BranchContext _instance = BranchContext._();
  static BranchContext get instance => _instance;

  BranchModel? _currentBranch;

  /// Get the currently selected branch (null = all branches / no filter)
  BranchModel? get currentBranch => _currentBranch;

  /// Get the current branch ID (null = no filter)
  String? get currentBranchId => _currentBranch?.id;

  /// Check if a branch is selected
  bool get hasBranch => _currentBranch != null;

  /// Set the current branch
  void setBranch(BranchModel? branch) {
    _currentBranch = branch;
    debugPrint('📍 BranchContext: Set to ${branch?.name ?? "All Branches"}');
  }

  /// Clear the current branch
  void clearBranch() {
    _currentBranch = null;
    debugPrint('📍 BranchContext: Branch cleared');
  }

  /// Filter a list of maps by branchId. Returns all items if no branch selected.
  /// Items without a branchId are included when no branch filter is active.
  /// When a branch IS selected, only items with matching branchId are returned.
  List<Map<String, dynamic>> filterByBranch(List<Map<String, dynamic>> items) {
    if (_currentBranch == null) {
      return items;
    }

    final branchId = _currentBranch!.id;
    return items.where((item) {
      final itemBranchId = item['branchId'] as String?;
      // If the item has no branchId, it was created before branch support
      // Include it only if no branch filter is active
      if (itemBranchId == null) return false;
      return itemBranchId == branchId;
    }).toList();
  }
}
