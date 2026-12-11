import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/widgets/toast_helper.dart';
import '../../data/models/prescription_model.dart';
import '../cubits/prescription_cubit.dart';

class PrescriptionManagementPage extends StatefulWidget {
  const PrescriptionManagementPage({super.key});

  @override
  State<PrescriptionManagementPage> createState() =>
      _PrescriptionManagementPageState();
}

class _PrescriptionManagementPageState
    extends State<PrescriptionManagementPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PrescriptionCubit>().loadPrescriptions();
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
                  Icons.receipt_long,
                  size: isMobile ? 28 : 32,
                  color: AppColors.primaryBlue,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Prescriptions',
                        style: TextStyle(
                          fontSize: isMobile ? 20 : 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Review and approve customer prescriptions',
                        style: TextStyle(
                          fontSize: isMobile ? 12 : 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                // Pending badge
                BlocBuilder<PrescriptionCubit, PrescriptionState>(
                  builder: (context, state) {
                    if (state.pendingCount == 0) return const SizedBox.shrink();
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warningBackground,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.warning.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        '${state.pendingCount} Pending',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.warning,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),

            SizedBox(height: spacing),

            // Search + Status Filter
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by customer, doctor, ID...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                context.read<PrescriptionCubit>().search('');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: AppColors.surface,
                    ),
                    onChanged: (v) =>
                        context.read<PrescriptionCubit>().search(v),
                  ),
                ),
                const SizedBox(width: 12),
                BlocBuilder<PrescriptionCubit, PrescriptionState>(
                  builder: (context, state) {
                    return PopupMenuButton<PrescriptionStatus?>(
                      icon: Icon(
                        Icons.filter_list,
                        color: state.filterStatus != null
                            ? AppColors.primaryBlue
                            : AppColors.textSecondary,
                      ),
                      tooltip: 'Filter by status',
                      itemBuilder: (ctx) => [
                        const PopupMenuItem(value: null, child: Text('All')),
                        const PopupMenuItem(
                          value: PrescriptionStatus.pending,
                          child: Text('Pending'),
                        ),
                        const PopupMenuItem(
                          value: PrescriptionStatus.approved,
                          child: Text('Approved'),
                        ),
                        const PopupMenuItem(
                          value: PrescriptionStatus.rejected,
                          child: Text('Rejected'),
                        ),
                        const PopupMenuItem(
                          value: PrescriptionStatus.expired,
                          child: Text('Expired'),
                        ),
                      ],
                      onSelected: (s) =>
                          context.read<PrescriptionCubit>().filterByStatus(s),
                    );
                  },
                ),
              ],
            ),

            SizedBox(height: spacing),

            // List
            Expanded(
              child: BlocConsumer<PrescriptionCubit, PrescriptionState>(
                listener: (context, state) {
                  if (state.error != null) {
                    motionSnackBarError(context, state.error!);
                    context.read<PrescriptionCubit>().clearError();
                  }
                },
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.filteredPrescriptions.isEmpty) {
                    return _buildEmpty();
                  }
                  return ListView.builder(
                    itemCount: state.filteredPrescriptions.length,
                    itemBuilder: (ctx, i) => _buildCard(
                      context,
                      state.filteredPrescriptions[i],
                      isMobile,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 64,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 16),
          Text(
            'No prescriptions found',
            style: TextStyle(fontSize: 18, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context, PrescriptionModel p, bool isMobile) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final statusColor = _statusColor(p.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.receipt_long, color: statusColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.customerName ?? p.customerId,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        'Dr. ${p.prescribedBy}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(p.status, statusColor),
                const SizedBox(width: 8),
                // Actions
                if (p.status == PrescriptionStatus.pending)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.check_circle,
                          color: AppColors.accentGreen,
                        ),
                        tooltip: 'Approve',
                        onPressed: () => _approve(context, p),
                      ),
                      IconButton(
                        icon: Icon(Icons.cancel, color: AppColors.accentRed),
                        tooltip: 'Reject',
                        onPressed: () => _reject(context, p),
                      ),
                    ],
                  ),
              ],
            ),
            const Divider(height: 20),
            // Details
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _chip(
                  Icons.calendar_today,
                  'Date: ${dateFormat.format(p.prescriptionDate)}',
                ),
                if (p.expiryDate != null)
                  _chip(
                    Icons.event_busy,
                    'Expires: ${dateFormat.format(p.expiryDate!)}',
                    color: p.expiryDate!.isBefore(DateTime.now())
                        ? AppColors.accentRed
                        : null,
                  ),
                _chip(
                  Icons.medication,
                  '${p.productBarcodes.length} product(s)',
                ),
              ],
            ),
            if (p.rejectionReason != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.errorBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: AppColors.accentRed,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Rejection reason: ${p.rejectionReason}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.accentRed,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (p.documentUrl != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => _viewDocument(context, p.documentUrl!),
                icon: const Icon(Icons.attach_file, size: 16),
                label: const Text('View Document'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(PrescriptionStatus status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String label, {Color? color}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color ?? AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color ?? AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Color _statusColor(PrescriptionStatus s) {
    switch (s) {
      case PrescriptionStatus.pending:
        return AppColors.warning;
      case PrescriptionStatus.approved:
        return AppColors.accentGreen;
      case PrescriptionStatus.rejected:
        return AppColors.accentRed;
      case PrescriptionStatus.expired:
        return AppColors.textMuted;
    }
  }

  void _approve(BuildContext context, PrescriptionModel p) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Approve Prescription'),
        content: Text(
          'Approve prescription for ${p.customerName ?? p.customerId}?\n\nThis confirms the prescription is valid.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<PrescriptionCubit>().approvePrescription(p.id);
              if (context.mounted) {
                motionSnackBarSuccess(context, 'Prescription approved');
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

  void _reject(BuildContext context, PrescriptionModel p) {
    final reasonController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Prescription'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Reject prescription for ${p.customerName ?? p.customerId}?'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Rejection Reason *',
                hintText: 'e.g., Prescription expired, illegible, etc.',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (reasonController.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              await context.read<PrescriptionCubit>().rejectPrescription(
                p.id,
                reasonController.text.trim(),
              );
              if (context.mounted) {
                motionSnackBarSuccess(context, 'Prescription rejected');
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

  void _viewDocument(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Prescription Document'),
        content: Text('Document URL:\n$url\n\nOpen in browser to view.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
