import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/permissions.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/widgets/permission_builder.dart';
import '../../../../core/widgets/toast_helper.dart';
import '../../data/models/return_model.dart';
import '../cubits/return_cubit.dart';
import '../cubits/return_state.dart';
import '../widgets/return_details_dialog.dart';
import 'create_return_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../feature/admin/data/models/user_model.dart';
import '../../../../core/utils/app_logger.dart';

class ReturnManagementPage extends StatefulWidget {
  const ReturnManagementPage({super.key});

  @override
  State<ReturnManagementPage> createState() => _ReturnManagementPageState();
}

class _ReturnManagementPageState extends State<ReturnManagementPage> {
  final TextEditingController _searchController = TextEditingController();
  UserModel? _currentUser;

  @override
  void initState() {
    super.initState();
    // Load returns on page load and fetch current user
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReturnCubit>().loadReturns();
      _fetchCurrentUser();
    });
  }

  Future<void> _fetchCurrentUser() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser != null) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(firebaseUser.uid)
            .get();

        if (doc.exists && mounted) {
          setState(() {
            _currentUser = UserModel.fromJson(
              doc.data() as Map<String, dynamic>,
            );
          });
        }
      } catch (e) {
        AppLogger.error('Failed to fetch current user', error: e);
      }
    }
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
                  Icons.assignment_return,
                  size: isMobile ? 28 : 32,
                  color: AppColors.primaryBlue,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Returns & Refunds',
                        style: TextStyle(
                          fontSize: isMobile ? 20 : 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Manage product returns and refund requests',
                        style: TextStyle(
                          fontSize: isMobile ? 12 : 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_currentUser != null)
                  PermissionBuilder(
                    user: _currentUser!,
                    permission: Permissions.canCreateReturn,
                    child: ElevatedButton.icon(
                      onPressed: () => _showCreateReturnPage(context),
                      icon: const Icon(Icons.add),
                      label: Text(isMobile ? 'New' : 'New Return'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: AppColors.pureWhite,
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 12 : 20,
                          vertical: isMobile ? 10 : 12,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            SizedBox(height: spacing),

            // Statistics Cards
            BlocBuilder<ReturnCubit, ReturnState>(
              builder: (context, state) {
                return _buildStatisticsCards(state, isMobile);
              },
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
                      hintText: 'Search by invoice, customer, or return ID...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                context.read<ReturnCubit>().searchReturns('');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      filled: true,
                      fillColor: AppColors.surface,
                    ),
                    onChanged: (value) {
                      context.read<ReturnCubit>().searchReturns(value);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                BlocBuilder<ReturnCubit, ReturnState>(
                  builder: (context, state) {
                    return PopupMenuButton<String?>(
                      icon: Icon(
                        Icons.filter_list,
                        color: state.selectedFilter != null
                            ? AppColors.primaryBlue
                            : AppColors.textSecondary,
                      ),
                      tooltip: 'Filter by status',
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: null,
                          child: Row(
                            children: [
                              Icon(Icons.all_inclusive),
                              SizedBox(width: 8),
                              Text('All Returns'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'pending',
                          child: Row(
                            children: [
                              Icon(
                                Icons.pending,
                                color: AppColors.accentOrange,
                              ),
                              SizedBox(width: 8),
                              Text('Pending'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'approved',
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: AppColors.accentGreen,
                              ),
                              SizedBox(width: 8),
                              Text('Approved'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'rejected',
                          child: Row(
                            children: [
                              Icon(Icons.cancel, color: AppColors.accentRed),
                              SizedBox(width: 8),
                              Text('Rejected'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'completed',
                          child: Row(
                            children: [
                              Icon(
                                Icons.done_all,
                                color: AppColors.primaryBlue,
                              ),
                              SizedBox(width: 8),
                              Text('Completed'),
                            ],
                          ),
                        ),
                      ],
                      onSelected: (value) {
                        context.read<ReturnCubit>().filterByStatus(value);
                      },
                    );
                  },
                ),
              ],
            ),

            SizedBox(height: spacing),

            // Returns List
            Expanded(
              child: BlocConsumer<ReturnCubit, ReturnState>(
                listener: (context, state) {
                  if (state.error != null) {
                    motionSnackBarError(context, state.error!);
                    context.read<ReturnCubit>().clearError();
                  }
                },
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.filteredReturns.isEmpty) {
                    return _buildEmptyState(context);
                  }

                  return _buildReturnsList(context, state, isMobile);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsCards(ReturnState state, bool isMobile) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total',
            '${state.returns.length}',
            Icons.assignment_return,
            AppColors.primaryBlue,
            isMobile,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Pending',
            '${state.pendingCount}',
            Icons.pending,
            AppColors.accentOrange,
            isMobile,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Approved',
            '${state.approvedReturns.length}',
            Icons.check_circle,
            AppColors.accentGreen,
            isMobile,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Rejected',
            '${state.rejectedReturns.length}',
            Icons.cancel,
            AppColors.accentRed,
            isMobile,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
    bool isMobile,
  ) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: isMobile ? 20 : 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: isMobile ? 20 : 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: isMobile ? 11 : 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.assignment_return_outlined,
            size: 64,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 16),
          Text(
            _searchController.text.isNotEmpty
                ? 'No returns match your search'
                : 'No returns yet',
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
                : 'Returns will appear here when customers request refunds',
            style: TextStyle(fontSize: 14, color: AppColors.textMuted),
            textAlign: TextAlign.center,
          ),
          if (_searchController.text.isEmpty) ...[
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _showCreateReturnPage(context),
              icon: const Icon(Icons.add),
              label: const Text('Create Return'),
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

  Widget _buildReturnsList(
    BuildContext context,
    ReturnState state,
    bool isMobile,
  ) {
    return ListView.builder(
      itemCount: state.filteredReturns.length,
      itemBuilder: (context, index) {
        final returnItem = state.filteredReturns[index];
        return _buildReturnCard(context, returnItem, isMobile);
      },
    );
  }

  Widget _buildReturnCard(
    BuildContext context,
    ReturnModel returnItem,
    bool isMobile,
  ) {
    final dateFormat = DateFormat('MMM dd, yyyy HH:mm');
    final statusColor = _getStatusColor(returnItem.status);
    final statusIcon = _getStatusIcon(returnItem.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: statusColor.withValues(alpha: 0.3), width: 1),
      ),
      child: InkWell(
        onTap: () => _showReturnDetails(context, returnItem),
        borderRadius: BorderRadius.circular(16),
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
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(statusIcon, color: statusColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Return #${returnItem.id.substring(0, 8)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dateFormat.format(returnItem.returnDate),
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(returnItem.status, isMobile),
                  const SizedBox(width: 8),
                  PopupMenuButton(
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'view',
                        child: Row(
                          children: [
                            Icon(Icons.visibility, size: 20),
                            SizedBox(width: 8),
                            Text('View Details'),
                          ],
                        ),
                      ),
                      if (returnItem.status == ReturnStatus.pending &&
                          (_currentUser?.isAdmin ?? false)) ...[
                        const PopupMenuItem(
                          value: 'approve',
                          child: Row(
                            children: [
                              Icon(
                                Icons.check,
                                size: 20,
                                color: AppColors.accentGreen,
                              ),
                              SizedBox(width: 8),
                              Text('Approve'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'reject',
                          child: Row(
                            children: [
                              Icon(
                                Icons.close,
                                size: 20,
                                color: AppColors.accentRed,
                              ),
                              SizedBox(width: 8),
                              Text('Reject'),
                            ],
                          ),
                        ),
                      ],
                    ],
                    onSelected: (value) {
                      switch (value) {
                        case 'view':
                          _showReturnDetails(context, returnItem);
                          break;
                        case 'approve':
                          _approveReturn(context, returnItem);
                          break;
                        case 'reject':
                          _rejectReturn(context, returnItem);
                          break;
                      }
                    },
                  ),
                ],
              ),

              const Divider(height: 24),

              // Return Details
              Row(
                children: [
                  Expanded(
                    child: _buildDetailColumn(
                      'Invoice',
                      '${returnItem.invoiceId.substring(0, 12)}...',
                      Icons.receipt,
                    ),
                  ),
                  Expanded(
                    child: _buildDetailColumn(
                      'Customer',
                      returnItem.customerName ?? 'N/A',
                      Icons.person,
                    ),
                  ),
                  Expanded(
                    child: _buildDetailColumn(
                      'Amount',
                      'ETB ${returnItem.totalAmount.toStringAsFixed(2)}',
                      Icons.attach_money,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Items and Refund Method
              Row(
                children: [
                  Expanded(
                    child: _buildDetailColumn(
                      'Items',
                      '${returnItem.items.length} item(s)',
                      Icons.inventory_2,
                    ),
                  ),
                  Expanded(
                    child: _buildDetailColumn(
                      'Refund Method',
                      returnItem.refundMethod.label,
                      Icons.payment,
                    ),
                  ),
                  Expanded(
                    child: _buildDetailColumn(
                      'Reason',
                      returnItem.reason,
                      Icons.comment,
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(ReturnStatus status, bool isMobile) {
    final color = _getStatusColor(status);
    final label = status.label;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 8 : 12,
        vertical: isMobile ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: isMobile ? 11 : 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildDetailColumn(
    String label,
    String value,
    IconData icon, {
    int? maxLines,
  }) {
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
          maxLines: maxLines,
          overflow: maxLines != null ? TextOverflow.ellipsis : null,
        ),
      ],
    );
  }

  Color _getStatusColor(ReturnStatus status) {
    switch (status) {
      case ReturnStatus.pending:
        return AppColors.accentOrange;
      case ReturnStatus.approved:
        return AppColors.accentGreen;
      case ReturnStatus.rejected:
        return AppColors.accentRed;
      case ReturnStatus.completed:
        return AppColors.primaryBlue;
    }
  }

  IconData _getStatusIcon(ReturnStatus status) {
    switch (status) {
      case ReturnStatus.pending:
        return Icons.pending;
      case ReturnStatus.approved:
        return Icons.check_circle;
      case ReturnStatus.rejected:
        return Icons.cancel;
      case ReturnStatus.completed:
        return Icons.done_all;
    }
  }

  void _showCreateReturnPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CreateReturnPage()),
    );
  }

  void _showReturnDetails(BuildContext context, ReturnModel returnItem) {
    showDialog(
      context: context,
      builder: (dialogContext) => ReturnDetailsDialog(returnItem: returnItem),
    );
  }

  void _approveReturn(BuildContext context, ReturnModel returnItem) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Approve Return'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Approve return for ETB ${returnItem.totalAmount.toStringAsFixed(2)}?',
            ),
            const SizedBox(height: 16),
            Text(
              'Refund will be issued via ${returnItem.refundMethod.label}',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              // Pop dialog immediately before async operation
              Navigator.pop(dialogContext);
              try {
                final processedBy =
                    _currentUser?.uid ??
                    FirebaseAuth.instance.currentUser?.uid ??
                    'unknown';
                await context.read<ReturnCubit>().approveReturn(
                  returnItem.id,
                  processedBy,
                  refundMethod: returnItem.refundMethod,
                );
                if (context.mounted) {
                  motionSnackBarSuccess(
                    context,
                    'Return approved successfully',
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  motionSnackBarError(context, 'Failed to approve: $e');
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentGreen,
              foregroundColor: AppColors.pureWhite,
            ),
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }

  void _rejectReturn(BuildContext context, ReturnModel returnItem) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reject Return'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Please provide a reason for rejection:'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Rejection Reason',
                border: OutlineInputBorder(),
                hintText: 'Enter reason...',
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              reasonController.dispose();
              Navigator.pop(dialogContext);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (reasonController.text.isEmpty) {
                motionSnackBarError(dialogContext, 'Please enter a reason');
                return;
              }

              final reason = reasonController.text;
              final processedBy =
                  _currentUser?.uid ??
                  FirebaseAuth.instance.currentUser?.uid ??
                  'unknown';

              // Pop immediately before async operation
              reasonController.dispose();
              Navigator.pop(dialogContext);

              try {
                await context.read<ReturnCubit>().rejectReturn(
                  returnItem.id,
                  processedBy,
                  reason,
                );
                if (context.mounted) {
                  motionSnackBarSuccess(context, 'Return rejected');
                }
              } catch (e) {
                if (context.mounted) {
                  motionSnackBarError(context, 'Failed to reject: $e');
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.accentRed,
              foregroundColor: AppColors.pureWhite,
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }
}
