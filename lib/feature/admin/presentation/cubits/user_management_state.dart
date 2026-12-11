import '../../data/models/user_model.dart';

class UserManagementState {
  final List<UserModel> users;
  final List<UserModel> filteredUsers;
  final bool isLoading;
  final String searchQuery;
  final String filterRole; // 'all', 'admin', 'user'
  final String sortBy; // 'email', 'role', 'date'

  UserManagementState({
    required this.users,
    required this.filteredUsers,
    this.isLoading = false,
    this.searchQuery = '',
    this.filterRole = 'all',
    this.sortBy = 'date',
  });

  factory UserManagementState.initial() {
    return UserManagementState(users: [], filteredUsers: [], isLoading: true);
  }

  UserManagementState copyWith({
    List<UserModel>? users,
    List<UserModel>? filteredUsers,
    bool? isLoading,
    String? searchQuery,
    String? filterRole,
    String? sortBy,
  }) {
    return UserManagementState(
      users: users ?? this.users,
      filteredUsers: filteredUsers ?? this.filteredUsers,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      filterRole: filterRole ?? this.filterRole,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}
