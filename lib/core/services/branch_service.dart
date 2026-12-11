import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../feature/admin/data/models/branch_model.dart';
import '../../feature/admin/data/models/user_model.dart';
import '../utils/app_logger.dart';

/// Global service that holds the current active branch context.
/// Used to filter all Firestore queries by branch.
class BranchService extends ChangeNotifier {
  static final BranchService _instance = BranchService._internal();
  factory BranchService() => _instance;
  BranchService._internal();

  BranchModel? _currentBranch;
  UserModel? _currentUser;
  List<BranchModel> _availableBranches = [];

  BranchModel? get currentBranch => _currentBranch;
  String? get currentBranchId => _currentBranch?.id;
  String? get currentBranchName => _currentBranch?.name;
  UserModel? get currentUser => _currentUser;
  List<BranchModel> get availableBranches => _availableBranches;

  /// Whether the current user is an admin (can see all branches)
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  /// Whether branch filtering is active
  bool get hasBranchFilter => _currentBranch != null;

  /// Initialize branch context for the currently logged-in user
  Future<void> initialize() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) {
      _reset();
      return;
    }

    try {
      // Fetch current user from Firestore
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      if (!userDoc.exists) {
        AppLogger.warning('BranchService: User document not found');
        _reset();
        return;
      }

      _currentUser = UserModel.fromJson({
        ...(userDoc.data() as Map<String, dynamic>),
        'uid': firebaseUser.uid,
      });

      AppLogger.info(
        'BranchService: User loaded - ${_currentUser!.email} (${_currentUser!.role})',
      );

      // Load available branches
      await _loadBranches();

      // Auto-select branch based on role:
      // - Admin: no branch filter by default (sees all)
      // - Staff: auto-select their assigned branch
      if (!isAdmin && _currentUser!.branchId != null) {
        final assignedBranch = _availableBranches
            .where((b) => b.id == _currentUser!.branchId)
            .firstOrNull;
        if (assignedBranch != null) {
          _currentBranch = assignedBranch;
          AppLogger.info(
            'BranchService: Auto-selected branch "${assignedBranch.name}" for staff user',
          );
        }
      }

      notifyListeners();
    } catch (e) {
      AppLogger.error('BranchService: Error during initialization', error: e);
      _reset();
    }
  }

  /// Load all available branches from Firestore
  Future<void> _loadBranches() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('branches')
          .where('isActive', isEqualTo: true)
          .get();

      _availableBranches = snapshot.docs
          .map((doc) => BranchModel.fromJson({...(doc.data()), 'id': doc.id}))
          .toList();

      AppLogger.info(
        'BranchService: Loaded ${_availableBranches.length} branches',
      );
    } catch (e) {
      // Gracefully handle permission denied or collection not existing yet
      AppLogger.warning('BranchService: Could not load branches - $e');
      _availableBranches = [];
    }
  }

  /// Switch to a different branch (admin only)
  void switchBranch(BranchModel? branch) {
    if (!isAdmin && branch?.id != _currentUser?.branchId) {
      AppLogger.warning(
        'BranchService: Non-admin cannot switch to another branch',
      );
      return;
    }
    _currentBranch = branch;
    AppLogger.info(
      'BranchService: Switched to branch "${branch?.name ?? "All Branches"}"',
    );
    notifyListeners();
  }

  /// Clear branch filter (admin only - shows all branches)
  void clearBranchFilter() {
    if (!isAdmin) return;
    _currentBranch = null;
    AppLogger.info('BranchService: Cleared branch filter (showing all)');
    notifyListeners();
  }

  /// Reset all state (call on logout)
  void _reset() {
    _currentBranch = null;
    _currentUser = null;
    _availableBranches = [];
    notifyListeners();
  }

  /// Call this when user logs out
  void onLogout() {
    _reset();
    AppLogger.info('BranchService: Reset on logout');
  }

  /// Build a Firestore query filtered by current branch (if any)
  /// Returns the query with branchId filter applied if a branch is selected
  Query applyBranchFilter(Query query) {
    if (_currentBranch != null) {
      return query.where('branchId', isEqualTo: _currentBranch!.id);
    }
    return query;
  }

  /// Check if a data item belongs to the current branch
  bool matchesBranch(String? itemBranchId) {
    if (_currentBranch == null) return true; // No filter = show all
    if (itemBranchId == null)
      return true; // No branch set on item = show everywhere
    return itemBranchId == _currentBranch!.id;
  }
}
