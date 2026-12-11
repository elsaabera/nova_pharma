import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/widgets/toast_helper.dart';
import '../../data/models/branch_model.dart';
import '../cubits/branch_cubit.dart';
import '../cubits/branch_state.dart';

class BranchManagementPage extends StatefulWidget {
  const BranchManagementPage({super.key});

  @override
  State<BranchManagementPage> createState() => _BranchManagementPageState();
}

class _BranchManagementPageState extends State<BranchManagementPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BranchCubit>().loadBranches();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final spacing = ResponsiveHelper.getResponsiveSpacing(context, 16);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: EdgeInsets.all(spacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  Icons.store,
                  size: isMobile ? 28 : 32,
                  color: AppColors.primaryBlue,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Branch Management',
                        style: TextStyle(
                          fontSize: isMobile ? 20 : 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Manage pharmacy branches and locations',
                        style: TextStyle(
                          fontSize: isMobile ? 12 : 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddBranchDialog(context),
                  icon: const Icon(Icons.add),
                  label: Text(isMobile ? 'Add' : 'Add Branch'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: AppColors.pureWhite,
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 12 : 20,
                      vertical: isMobile ? 10 : 12,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: spacing),

            // Search Bar
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search branches...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                context.read<BranchCubit>().searchBranches('');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: AppColors.surface,
                    ),
                    onChanged: (value) {
                      context.read<BranchCubit>().searchBranches(value);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                BlocBuilder<BranchCubit, BranchState>(
                  builder: (context, state) {
                    return PopupMenuButton<bool?>(
                      icon: Icon(
                        Icons.filter_list,
                        color: state.filterActive != null
                            ? AppColors.primaryBlue
                            : AppColors.textSecondary,
                      ),
                      tooltip: 'Filter',
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: null,
                          child: Row(
                            children: [
                              Icon(Icons.all_inclusive),
                              SizedBox(width: 8),
                              Text('All Branches'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: true,
                          child: Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.green),
                              SizedBox(width: 8),
                              Text('Active Only'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: false,
                          child: Row(
                            children: [
                              Icon(Icons.cancel, color: Colors.red),
                              SizedBox(width: 8),
                              Text('Inactive Only'),
                            ],
                          ),
                        ),
                      ],
                      onSelected: (value) {
                        context.read<BranchCubit>().filterByStatus(value);
                      },
                    );
                  },
                ),
              ],
            ),

            SizedBox(height: spacing),

            // Branch List
            Expanded(
              child: BlocConsumer<BranchCubit, BranchState>(
                listener: (context, state) {
                  if (state.error != null) {
                    motionSnackBarError(context, state.error!);
                    context.read<BranchCubit>().clearError();
                  }
                },
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.filteredBranches.isEmpty) {
                    return _buildEmptyState(context);
                  }
                  return _buildBranchList(context, state, isMobile);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.store_outlined, size: 64, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(
            _searchController.text.isNotEmpty
                ? 'No branches match your search'
                : 'No branches yet',
            style: TextStyle(
              fontSize: 18,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchController.text.isNotEmpty
                ? 'Try a different search term'
                : 'Add your first branch to get started',
            style: TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
          if (_searchController.text.isEmpty) ...[
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _showAddBranchDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Branch'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: AppColors.pureWhite,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBranchList(
    BuildContext context,
    BranchState state,
    bool isMobile,
  ) {
    return ListView.builder(
      itemCount: state.filteredBranches.length,
      itemBuilder: (context, index) {
        return _buildBranchCard(
          context,
          state.filteredBranches[index],
          isMobile,
        );
      },
    );
  }

  Widget _buildBranchCard(
    BuildContext context,
    BranchModel branch,
    bool isMobile,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: branch.isActive
              ? Colors.transparent
              : AppColors.accentRed.withValues(alpha: 0.2),
          width: branch.isActive ? 0 : 2,
        ),
      ),
      child: InkWell(
        onTap: () => _showEditBranchDialog(context, branch),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: branch.isActive
                          ? AppColors.primaryBlue.withValues(alpha: 0.1)
                          : AppColors.accentRed.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.store,
                      color: branch.isActive
                          ? AppColors.primaryBlue
                          : AppColors.accentRed,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          branch.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: branch.isActive
                                ? AppColors.successBackground
                                : AppColors.errorBackground,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            branch.isActive ? 'Active' : 'Inactive',
                            style: TextStyle(
                              fontSize: 11,
                              color: branch.isActive
                                  ? AppColors.accentGreen
                                  : AppColors.accentRed,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton(
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 20),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'toggle',
                        child: Row(
                          children: [
                            Icon(
                              branch.isActive
                                  ? Icons.block
                                  : Icons.check_circle,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(branch.isActive ? 'Deactivate' : 'Activate'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete,
                              size: 20,
                              color: AppColors.accentRed,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Delete',
                              style: TextStyle(color: AppColors.accentRed),
                            ),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      switch (value) {
                        case 'edit':
                          _showEditBranchDialog(context, branch);
                          break;
                        case 'toggle':
                          _toggleBranchStatus(context, branch);
                          break;
                        case 'delete':
                          _deleteBranch(context, branch);
                          break;
                      }
                    },
                  ),
                ],
              ),
              const Divider(height: 24),
              // Details
              if (branch.address != null) ...[
                _buildInfoRow(Icons.location_on, branch.address!),
                const SizedBox(height: 8),
              ],
              if (branch.phone != null) ...[
                _buildInfoRow(Icons.phone, branch.phone!),
                const SizedBox(height: 8),
              ],
              if (branch.email != null)
                _buildInfoRow(Icons.email, branch.email!),
              if (branch.managerName != null) ...[
                const SizedBox(height: 8),
                _buildInfoRow(Icons.person, 'Manager: ${branch.managerName}'),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
        ),
      ],
    );
  }

  void _showAddBranchDialog(BuildContext context) {
    _showBranchFormDialog(context, null);
  }

  void _showEditBranchDialog(BuildContext context, BranchModel branch) {
    _showBranchFormDialog(context, branch);
  }

  void _showBranchFormDialog(BuildContext context, BranchModel? existing) {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final addressController = TextEditingController(
      text: existing?.address ?? '',
    );
    final phoneController = TextEditingController(text: existing?.phone ?? '');
    final emailController = TextEditingController(text: existing?.email ?? '');
    final managerNameController = TextEditingController(
      text: existing?.managerName ?? '',
    );
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(existing == null ? 'Add Branch' : 'Edit Branch'),
        content: SizedBox(
          width: 400,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Branch Name *',
                      prefixIcon: Icon(Icons.store),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Name is required'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: addressController,
                    decoration: const InputDecoration(
                      labelText: 'Address',
                      prefixIcon: Icon(Icons.location_on),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Phone',
                      prefixIcon: Icon(Icons.phone),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: managerNameController,
                    decoration: const InputDecoration(
                      labelText: 'Manager Name',
                      prefixIcon: Icon(Icons.person),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                final branch = BranchModel(
                  id: existing?.id ?? const Uuid().v4(),
                  name: nameController.text.trim(),
                  address: addressController.text.trim().isEmpty
                      ? null
                      : addressController.text.trim(),
                  phone: phoneController.text.trim().isEmpty
                      ? null
                      : phoneController.text.trim(),
                  email: emailController.text.trim().isEmpty
                      ? null
                      : emailController.text.trim(),
                  managerId: existing?.managerId ?? '',
                  managerName: managerNameController.text.trim().isEmpty
                      ? null
                      : managerNameController.text.trim(),
                  isActive: existing?.isActive ?? true,
                  createdAt: existing?.createdAt ?? DateTime.now(),
                );

                try {
                  if (existing == null) {
                    await context.read<BranchCubit>().addBranch(branch);
                    if (context.mounted)
                      motionSnackBarSuccess(
                        context,
                        'Branch added successfully',
                      );
                  } else {
                    await context.read<BranchCubit>().updateBranch(branch);
                    if (context.mounted)
                      motionSnackBarSuccess(
                        context,
                        'Branch updated successfully',
                      );
                  }
                  if (context.mounted) Navigator.pop(dialogContext);
                } catch (e) {
                  if (context.mounted)
                    motionSnackBarError(context, 'Failed: $e');
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: AppColors.pureWhite,
            ),
            child: Text(existing == null ? 'Add' : 'Update'),
          ),
        ],
      ),
    );
  }

  void _toggleBranchStatus(BuildContext context, BranchModel branch) async {
    try {
      await context.read<BranchCubit>().toggleBranchStatus(
        branch.id,
        !branch.isActive,
      );
      if (context.mounted) {
        motionSnackBarSuccess(
          context,
          branch.isActive ? 'Branch deactivated' : 'Branch activated',
        );
      }
    } catch (e) {
      if (context.mounted) motionSnackBarError(context, 'Failed: $e');
    }
  }

  void _deleteBranch(BuildContext context, BranchModel branch) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Branch'),
        content: Text('Are you sure you want to delete "${branch.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await context.read<BranchCubit>().deleteBranch(branch.id);
                if (context.mounted) {
                  Navigator.pop(dialogContext);
                  motionSnackBarSuccess(context, 'Branch deleted');
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(dialogContext);
                  motionSnackBarError(context, 'Failed: $e');
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentRed,
              foregroundColor: AppColors.pureWhite,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
