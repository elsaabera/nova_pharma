import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/user_model.dart';
import '../../data/sources/user_data_source.dart';
import 'user_management_state.dart';

class UserManagementCubit extends Cubit<UserManagementState> {
  final UserDataSource dataSource;

  UserManagementCubit(this.dataSource) : super(UserManagementState.initial());

  Future<void> loadUsers() async {
    emit(state.copyWith(isLoading: true));

    try {
      debugPrint('📱 Loading users...');
      final usersData = await dataSource.fetchUsers();
      final users = usersData.map((data) => UserModel.fromJson(data)).toList();

      debugPrint('✅ Loaded ${users.length} users');
      emit(state.copyWith(users: users, isLoading: false));
      _applyFilters();
    } catch (e) {
      debugPrint('❌ ERROR loading users: $e');
      emit(state.copyWith(users: [], filteredUsers: [], isLoading: false));
    }
  }

  Future<void> addUser(UserModel user) async {
    try {
      await dataSource.addUser(user.toJson());
      await loadUsers();
    } catch (e) {
      debugPrint('❌ ERROR adding user: $e');
      rethrow;
    }
  }

  Future<void> updateUser(UserModel user) async {
    try {
      await dataSource.updateUser(user.uid, user.toJson());
      await loadUsers();
    } catch (e) {
      debugPrint('❌ ERROR updating user: $e');
      rethrow;
    }
  }

  Future<void> deleteUser(String uid) async {
    try {
      await dataSource.deleteUser(uid);
      await loadUsers();
    } catch (e) {
      debugPrint('❌ ERROR deleting user: $e');
      rethrow;
    }
  }

  Future<void> toggleUserStatus(String uid, bool isActive) async {
    try {
      await dataSource.toggleUserStatus(uid, isActive);
      await loadUsers();
    } catch (e) {
      debugPrint('❌ ERROR toggling user status: $e');
      rethrow;
    }
  }

  void updateSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
    _applyFilters();
  }

  void updateFilterRole(String role) {
    emit(state.copyWith(filterRole: role));
    _applyFilters();
  }

  void updateSortBy(String sortBy) {
    emit(state.copyWith(sortBy: sortBy));
    _applyFilters();
  }

  void _applyFilters() {
    List<UserModel> filtered = List.from(state.users);

    // Apply search filter
    if (state.searchQuery.isNotEmpty) {
      filtered = filtered.where((user) {
        return user.email.toLowerCase().contains(
              state.searchQuery.toLowerCase(),
            ) ||
            (user.displayName?.toLowerCase().contains(
                  state.searchQuery.toLowerCase(),
                ) ??
                false);
      }).toList();
    }

    // Apply role filter
    if (state.filterRole != 'all') {
      filtered = filtered
          .where((user) => user.role == state.filterRole)
          .toList();
    }

    // Apply sorting
    switch (state.sortBy) {
      case 'email':
        filtered.sort((a, b) => a.email.compareTo(b.email));
        break;
      case 'role':
        filtered.sort((a, b) => a.role.compareTo(b.role));
        break;
      case 'date':
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }

    emit(state.copyWith(filteredUsers: filtered));
  }
}
