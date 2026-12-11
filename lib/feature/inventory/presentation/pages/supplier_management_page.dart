import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/widgets/toast_helper.dart';
import '../../../pos/data/models/supplier_model.dart';
import '../cubits/supplier_cubit.dart';
import '../cubits/supplier_state.dart';
import '../widgets/supplier_form_dialog.dart';

class SupplierManagementPage extends StatefulWidget {
  const SupplierManagementPage({super.key});

  @override
  State<SupplierManagementPage> createState() => _SupplierManagementPageState();
}

class _SupplierManagementPageState extends State<SupplierManagementPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load suppliers on page load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SupplierCubit>().loadSuppliers();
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
                  Icons.business,
                  size: isMobile ? 28 : 32,
                  color: AppColors.primaryBlue,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Supplier Management',
                        style: TextStyle(
                          fontSize: isMobile ? 20 : 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Manage your product suppliers',
                        style: TextStyle(
                          fontSize: isMobile ? 12 : 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddSupplierDialog(context),
                  icon: const Icon(Icons.add),
                  label: Text(isMobile ? 'Add' : 'Add Supplier'),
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

            // Search and Filter Bar
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search suppliers...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                context.read<SupplierCubit>().searchSuppliers(
                                  '',
                                );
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
                      context.read<SupplierCubit>().searchSuppliers(value);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                BlocBuilder<SupplierCubit, SupplierState>(
                  builder: (context, state) {
                    return PopupMenuButton<bool?>(
                      icon: Icon(
                        Icons.filter_list,
                        color: state.showActiveOnly != null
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
                              Text('All Suppliers'),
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
                        context.read<SupplierCubit>().filterByStatus(value);
                      },
                    );
                  },
                ),
              ],
            ),

            SizedBox(height: spacing),

            // Supplier List
            Expanded(
              child: BlocConsumer<SupplierCubit, SupplierState>(
                listener: (context, state) {
                  if (state.error != null) {
                    motionSnackBarError(context, state.error!);
                    context.read<SupplierCubit>().clearError();
                  }
                },
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.filteredSuppliers.isEmpty) {
                    return _buildEmptyState(context);
                  }

                  return _buildSupplierGrid(context, state, isMobile);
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
          Icon(Icons.business_outlined, size: 64, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(
            _searchController.text.isNotEmpty
                ? 'No suppliers match your search'
                : 'No suppliers yet',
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
                : 'Add your first supplier to get started',
            style: TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
          if (_searchController.text.isEmpty) ...[
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _showAddSupplierDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Supplier'),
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

  Widget _buildSupplierGrid(
    BuildContext context,
    SupplierState state,
    bool isMobile,
  ) {
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 1 : 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: isMobile ? 2.5 : 3,
      ),
      itemCount: state.filteredSuppliers.length,
      itemBuilder: (context, index) {
        final supplier = state.filteredSuppliers[index];
        return _buildSupplierCard(context, supplier, isMobile);
      },
    );
  }

  Widget _buildSupplierCard(
    BuildContext context,
    SupplierModel supplier,
    bool isMobile,
  ) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: supplier.isActive ? Colors.transparent : Colors.red.shade200,
          width: supplier.isActive ? 0 : 2,
        ),
      ),
      child: InkWell(
        onTap: () => _showEditSupplierDialog(context, supplier),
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
                      color: supplier.isActive
                          ? AppColors.primaryBlue.withValues(alpha: 0.1)
                          : AppColors.accentRed.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.business,
                      color: supplier.isActive
                          ? AppColors.primaryBlue
                          : AppColors.accentRed,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          supplier.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: supplier.isActive
                                ? AppColors.successBackground
                                : AppColors.errorBackground,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            supplier.isActive ? 'Active' : 'Inactive',
                            style: TextStyle(
                              fontSize: 11,
                              color: supplier.isActive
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
                              supplier.isActive
                                  ? Icons.block
                                  : Icons.check_circle,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(supplier.isActive ? 'Deactivate' : 'Activate'),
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
                          _showEditSupplierDialog(context, supplier);
                          break;
                        case 'toggle':
                          _toggleSupplierStatus(context, supplier);
                          break;
                        case 'delete':
                          _deleteSupplier(context, supplier);
                          break;
                      }
                    },
                  ),
                ],
              ),

              const Divider(height: 24),

              // Contact Info
              _buildInfoRow(Icons.email, supplier.email),
              const SizedBox(height: 8),
              _buildInfoRow(Icons.phone, supplier.phone),
              const SizedBox(height: 8),
              _buildInfoRow(Icons.location_on, supplier.address, maxLines: 1),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text, {int? maxLines}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            maxLines: maxLines,
            overflow: maxLines != null ? TextOverflow.ellipsis : null,
          ),
        ),
      ],
    );
  }

  void _showAddSupplierDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => SupplierFormDialog(
        onSubmit: (supplier) async {
          try {
            await context.read<SupplierCubit>().addSupplier(supplier);
            if (context.mounted) {
              Navigator.pop(dialogContext);
              motionSnackBarSuccess(context, 'Supplier added successfully');
            }
          } catch (e) {
            if (context.mounted) {
              motionSnackBarError(context, 'Failed to add supplier: $e');
            }
          }
        },
      ),
    );
  }

  void _showEditSupplierDialog(BuildContext context, SupplierModel supplier) {
    showDialog(
      context: context,
      builder: (dialogContext) => SupplierFormDialog(
        supplier: supplier,
        onSubmit: (updatedSupplier) async {
          try {
            await context.read<SupplierCubit>().updateSupplier(updatedSupplier);
            if (context.mounted) {
              Navigator.pop(dialogContext);
              motionSnackBarSuccess(context, 'Supplier updated successfully');
            }
          } catch (e) {
            if (context.mounted) {
              motionSnackBarError(context, 'Failed to update supplier: $e');
            }
          }
        },
      ),
    );
  }

  void _toggleSupplierStatus(
    BuildContext context,
    SupplierModel supplier,
  ) async {
    try {
      await context.read<SupplierCubit>().toggleSupplierStatus(
        supplier.id,
        !supplier.isActive,
      );
      if (context.mounted) {
        motionSnackBarSuccess(
          context,
          supplier.isActive ? 'Supplier deactivated' : 'Supplier activated',
        );
      }
    } catch (e) {
      if (context.mounted) {
        motionSnackBarError(context, 'Failed to update status: $e');
      }
    }
  }

  void _deleteSupplier(BuildContext context, SupplierModel supplier) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Supplier'),
        content: Text(
          'Are you sure you want to delete "${supplier.name}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await context.read<SupplierCubit>().deleteSupplier(supplier.id);
                if (context.mounted) {
                  Navigator.pop(dialogContext);
                  motionSnackBarSuccess(context, 'Supplier deleted');
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(dialogContext);
                  motionSnackBarError(context, 'Failed to delete: $e');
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
