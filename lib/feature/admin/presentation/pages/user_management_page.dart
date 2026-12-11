import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_pos/core/constants/colors.dart';
import 'package:nova_pos/core/responsive/responsive_layout.dart';
import 'package:nova_pos/core/theme/text_styles.dart';
import 'package:nova_pos/core/widgets/toast_helper.dart';
import '../../data/models/user_model.dart';
import '../cubits/user_management_cubit.dart';
import '../cubits/user_management_state.dart';
import '../widgets/user_dialog.dart';

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({super.key});

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<UserManagementCubit>().loadUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final padding = ResponsiveHelper.getScreenPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: padding,
        child: BlocBuilder<UserManagementCubit, UserManagementState>(
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            return Column(
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'User Management',
                      style: AppStyles.heading1.copyWith(
                        fontSize: isMobile ? 24 : 28,
                      ),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => _showAddUserDialog(context),
                      icon: const Icon(Icons.person_add),
                      label: Text(isMobile ? 'Add' : 'Add User'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 16 : 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Filters and Search
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    // Search
                    SizedBox(
                      width: isMobile ? double.infinity : 300,
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Search by email or name...',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        onChanged: (value) {
                          context.read<UserManagementCubit>().updateSearchQuery(
                            value,
                          );
                        },
                      ),
                    ),

                    // Role Filter
                    DropdownButton<String>(
                      value: state.filterRole,
                      items: const [
                        DropdownMenuItem(
                          value: 'all',
                          child: Text('All Roles'),
                        ),
                        DropdownMenuItem(value: 'admin', child: Text('Admin')),
                        DropdownMenuItem(value: 'user', child: Text('Staff')),
                        DropdownMenuItem(
                          value: 'customer',
                          child: Text('Customer'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          context.read<UserManagementCubit>().updateFilterRole(
                            value,
                          );
                        }
                      },
                    ),

                    // Sort By
                    DropdownButton<String>(
                      value: state.sortBy,
                      items: const [
                        DropdownMenuItem(
                          value: 'date',
                          child: Text('Sort by Date'),
                        ),
                        DropdownMenuItem(
                          value: 'email',
                          child: Text('Sort by Email'),
                        ),
                        DropdownMenuItem(
                          value: 'role',
                          child: Text('Sort by Role'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          context.read<UserManagementCubit>().updateSortBy(
                            value,
                          );
                        }
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // User Count
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${state.filteredUsers.length} users found',
                    style: AppStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Users List
                Expanded(
                  child: state.filteredUsers.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.people_outline,
                                size: 64,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No users found',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: state.filteredUsers.length,
                          itemBuilder: (context, index) {
                            final user = state.filteredUsers[index];
                            return _buildUserCard(context, user, isMobile);
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildUserCard(BuildContext context, UserModel user, bool isMobile) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              radius: isMobile ? 24 : 28,
              backgroundColor: user.role == 'admin'
                  ? Colors.purple.shade100
                  : AppColors.primaryBlue.withOpacity(0.15),
              child: Icon(
                user.role == 'admin'
                    ? Icons.admin_panel_settings
                    : Icons.person,
                color: user.role == 'admin' ? Colors.purple : AppColors.primaryBlue,
                size: isMobile ? 24 : 28,
              ),
            ),

            const SizedBox(width: 16),

            // User Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.displayName ?? user.email,
                    style: AppStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: isMobile ? 14 : 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    style: AppStyles.caption.copyWith(
                      fontSize: isMobile ? 12 : 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: user.role == 'admin'
                              ? Colors.purple.shade50
                              : AppColors.primaryBlue.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          user.role.toUpperCase(),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: user.role == 'admin'
                                ? Colors.purple
                                : AppColors.primaryBlue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: user.isActive
                              ? Colors.green.shade50
                              : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          user.isActive ? 'ACTIVE' : 'INACTIVE',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: user.isActive ? Colors.green : Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Actions
            if (!isMobile)
              Row(
                children: [
                  IconButton(
                    icon: Icon(
                      user.isActive ? Icons.block : Icons.check_circle,
                      color: user.isActive ? Colors.orange : Colors.green,
                    ),
                    tooltip: user.isActive ? 'Deactivate' : 'Activate',
                    onPressed: () => _toggleUserStatus(context, user),
                  ),
                  IconButton(
                    icon: Icon(Icons.edit, color: AppColors.primaryBlue),
                    tooltip: 'Edit',
                    onPressed: () => _showEditUserDialog(context, user),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    tooltip: 'Delete',
                    onPressed: () => _confirmDelete(context, user),
                  ),
                ],
              )
            else
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'toggle':
                      _toggleUserStatus(context, user);
                      break;
                    case 'edit':
                      _showEditUserDialog(context, user);
                      break;
                    case 'delete':
                      _confirmDelete(context, user);
                      break;
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'toggle',
                    child: Row(
                      children: [
                        Icon(
                          user.isActive ? Icons.block : Icons.check_circle,
                          color: user.isActive ? Colors.orange : Colors.green,
                        ),
                        const SizedBox(width: 8),
                        Text(user.isActive ? 'Deactivate' : 'Activate'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit, color: AppColors.primaryBlue),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _showAddUserDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => UserDialog(
        onSubmit: (user) async {
          try {
            await context.read<UserManagementCubit>().addUser(user);
            if (mounted) {
              motionSnackBarSuccess(
                context,
                'Invite created — user will get this role when they sign up',
              );
            }
          } catch (e) {
            if (mounted) {
              motionSnackBarError(context, 'Failed to add user: $e');
            }
          }
        },
      ),
    );
  }

  void _showEditUserDialog(BuildContext context, UserModel user) {
    showDialog(
      context: context,
      builder: (dialogContext) => UserDialog(
        user: user,
        onSubmit: (updatedUser) async {
          try {
            await context.read<UserManagementCubit>().updateUser(updatedUser);
            if (mounted) {
              motionSnackBarSuccess(context, 'User updated successfully');
            }
          } catch (e) {
            if (mounted) {
              motionSnackBarError(context, 'Failed to update user: $e');
            }
          }
        },
      ),
    );
  }

  void _toggleUserStatus(BuildContext context, UserModel user) async {
    try {
      await context.read<UserManagementCubit>().toggleUserStatus(
        user.uid,
        !user.isActive,
      );
      if (mounted) {
        motionSnackBarSuccess(
          context,
          'User ${user.isActive ? "deactivated" : "activated"} successfully',
        );
      }
    } catch (e) {
      if (mounted) {
        motionSnackBarError(context, 'Failed to toggle user status: $e');
      }
    }
  }

  void _confirmDelete(BuildContext context, UserModel user) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Are you sure you want to delete ${user.email}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              try {
                await context.read<UserManagementCubit>().deleteUser(user.uid);
                if (mounted) {
                  motionSnackBarSuccess(context, 'User deleted successfully');
                }
              } catch (e) {
                if (mounted) {
                  motionSnackBarError(context, 'Failed to delete user: $e');
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
