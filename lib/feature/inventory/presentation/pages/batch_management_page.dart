import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/widgets/toast_helper.dart';
import '../../../pos/data/models/batch_model.dart';
import '../cubits/batch_cubit.dart';
import '../cubits/batch_state.dart';
import '../widgets/batch_form_dialog.dart';
import '../widgets/batch_expiry_indicator.dart';

class BatchManagementPage extends StatefulWidget {
  const BatchManagementPage({super.key});

  @override
  State<BatchManagementPage> createState() => _BatchManagementPageState();
}

class _BatchManagementPageState extends State<BatchManagementPage> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BatchCubit>().loadBatches();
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
                  Icons.inventory_2,
                  size: isMobile ? 28 : 32,
                  color: AppColors.primaryBlue,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Batch Management',
                        style: TextStyle(
                          fontSize: isMobile ? 20 : 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Track product batches and expiry dates',
                        style: TextStyle(
                          fontSize: isMobile ? 12 : 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddBatchDialog(context),
                  icon: const Icon(Icons.add),
                  label: Text(isMobile ? 'Add' : 'Add Batch'),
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

            // Alert Summary
            BlocBuilder<BatchCubit, BatchState>(
              builder: (context, state) {
                if (state.totalAlerts > 0) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: Colors.orange,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${state.totalAlerts} Batches Need Attention',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${state.expiredBatches.length} expired, ${state.nearExpiryBatches.length} expiring soon',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _selectedFilter = 'expired';
                            });
                            context.read<BatchCubit>().filterByExpiryStatus(
                              'expired',
                            );
                          },
                          child: const Text('View'),
                        ),
                      ],
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),

            // Search and Filter
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by batch number or product...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                context.read<BatchCubit>().searchBatches('');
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
                      context.read<BatchCubit>().searchBatches(value);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                PopupMenuButton<String?>(
                  icon: Icon(
                    Icons.filter_list,
                    color: _selectedFilter != null
                        ? AppColors.primaryBlue
                        : AppColors.textSecondary,
                  ),
                  tooltip: 'Filter by expiry status',
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: null,
                      child: Row(
                        children: [
                          Icon(Icons.all_inclusive),
                          SizedBox(width: 8),
                          Text('All Batches'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'expired',
                      child: Row(
                        children: [
                          Icon(Icons.error, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Expired Only'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'nearExpiry',
                      child: Row(
                        children: [
                          Icon(Icons.warning, color: Colors.orange),
                          SizedBox(width: 8),
                          Text('Expiring Soon'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'good',
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, color: Colors.green),
                          SizedBox(width: 8),
                          Text('Good Condition'),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) {
                    setState(() {
                      _selectedFilter = value;
                    });
                    context.read<BatchCubit>().filterByExpiryStatus(value);
                  },
                ),
              ],
            ),

            SizedBox(height: spacing),

            // Batch List
            Expanded(
              child: BlocConsumer<BatchCubit, BatchState>(
                listener: (context, state) {
                  if (state.error != null) {
                    motionSnackBarError(context, state.error!);
                    context.read<BatchCubit>().clearError();
                  }
                },
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.filteredBatches.isEmpty) {
                    return _buildEmptyState(context);
                  }

                  return _buildBatchList(context, state, isMobile);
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
          Icon(
            Icons.inventory_2_outlined,
            size: 64,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 16),
          Text(
            _searchController.text.isNotEmpty || _selectedFilter != null
                ? 'No batches match your filters'
                : 'No batches yet',
            style: TextStyle(
              fontSize: 18,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchController.text.isNotEmpty || _selectedFilter != null
                ? 'Try different search or filter'
                : 'Add your first batch to start tracking',
            style: TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
          if (_searchController.text.isEmpty && _selectedFilter == null) ...[
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _showAddBatchDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Batch'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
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

  Widget _buildBatchList(
    BuildContext context,
    BatchState state,
    bool isMobile,
  ) {
    return ListView.builder(
      itemCount: state.filteredBatches.length,
      itemBuilder: (context, index) {
        final batch = state.filteredBatches[index];
        return _buildBatchCard(context, batch, isMobile);
      },
    );
  }

  Widget _buildBatchCard(
    BuildContext context,
    BatchModel batch,
    bool isMobile,
  ) {
    final dateFormat = DateFormat('MMM dd, yyyy');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: batch.isExpired
              ? Colors.red.shade200
              : batch.isNearExpiry
              ? Colors.orange.shade200
              : Colors.transparent,
          width: batch.isExpired || batch.isNearExpiry ? 2 : 0,
        ),
      ),
      child: InkWell(
        onTap: () => _showEditBatchDialog(context, batch),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: batch.isExpired
                          ? Colors.red.withValues(alpha: 0.1)
                          : batch.isNearExpiry
                          ? Colors.orange.withValues(alpha: 0.1)
                          : Colors.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.inventory_2,
                      color: batch.isExpired
                          ? Colors.red
                          : batch.isNearExpiry
                          ? Colors.orange
                          : Colors.green,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          batch.batchNumber,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Product: ${batch.productBarcode}',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  BatchExpiryIndicator(batch: batch),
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
                      const PopupMenuItem(
                        value: 'deactivate',
                        child: Row(
                          children: [
                            Icon(Icons.block, size: 20),
                            SizedBox(width: 8),
                            Text('Deactivate'),
                          ],
                        ),
                      ),
                    ],
                    onSelected: (value) {
                      switch (value) {
                        case 'edit':
                          _showEditBatchDialog(context, batch);
                          break;
                        case 'deactivate':
                          _deactivateBatch(context, batch);
                          break;
                      }
                    },
                  ),
                ],
              ),

              const Divider(height: 24),

              // Batch Details
              Row(
                children: [
                  Expanded(
                    child: _buildDetailColumn(
                      'Quantity',
                      '${batch.quantity}',
                      Icons.numbers,
                    ),
                  ),
                  Expanded(
                    child: _buildDetailColumn(
                      'Cost Price',
                      'ETB ${batch.costPrice.toStringAsFixed(2)}',
                      Icons.attach_money,
                    ),
                  ),
                  Expanded(
                    child: _buildDetailColumn(
                      'Expiry Date',
                      dateFormat.format(batch.expiryDate),
                      Icons.calendar_today,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Secondary Details
              Row(
                children: [
                  Expanded(
                    child: _buildDetailColumn(
                      'Received',
                      dateFormat.format(batch.receivedDate),
                      Icons.download,
                    ),
                  ),
                  Expanded(
                    child: _buildDetailColumn(
                      'Days Until Expiry',
                      batch.isExpired
                          ? 'Expired'
                          : '${batch.daysUntilExpiry} days',
                      Icons.timer,
                    ),
                  ),
                  const Expanded(child: SizedBox()),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailColumn(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  void _showAddBatchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => BatchFormDialog(
        onSubmit: (batch) async {
          try {
            await context.read<BatchCubit>().addBatch(batch);
            if (context.mounted) {
              Navigator.pop(dialogContext);
              motionSnackBarSuccess(context, 'Batch added successfully');
            }
          } catch (e) {
            if (context.mounted) {
              motionSnackBarError(context, 'Failed to add batch: $e');
            }
          }
        },
      ),
    );
  }

  void _showEditBatchDialog(BuildContext context, BatchModel batch) {
    showDialog(
      context: context,
      builder: (dialogContext) => BatchFormDialog(
        batch: batch,
        onSubmit: (updatedBatch) async {
          try {
            await context.read<BatchCubit>().updateBatch(updatedBatch);
            if (context.mounted) {
              Navigator.pop(dialogContext);
              motionSnackBarSuccess(context, 'Batch updated successfully');
            }
          } catch (e) {
            if (context.mounted) {
              motionSnackBarError(context, 'Failed to update batch: $e');
            }
          }
        },
      ),
    );
  }

  void _deactivateBatch(BuildContext context, BatchModel batch) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Deactivate Batch'),
        content: Text(
          'Are you sure you want to deactivate batch "${batch.batchNumber}"?\n\n'
          'This batch will no longer be available for sales.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await context.read<BatchCubit>().deactivateBatch(batch.id);
                if (context.mounted) {
                  Navigator.pop(dialogContext);
                  motionSnackBarSuccess(context, 'Batch deactivated');
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(dialogContext);
                  motionSnackBarError(context, 'Failed to deactivate: $e');
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );
  }
}
