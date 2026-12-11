import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/widgets/toast_helper.dart';
import '../../data/models/commission_model.dart';
import '../cubits/commission_cubit.dart';

class CommissionManagementPage extends StatefulWidget {
  const CommissionManagementPage({super.key});

  @override
  State<CommissionManagementPage> createState() =>
      _CommissionManagementPageState();
}

class _CommissionManagementPageState extends State<CommissionManagementPage> {
  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CommissionCubit>().loadAll();
    });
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
                  Icons.payments,
                  size: isMobile ? 28 : 32,
                  color: AppColors.primaryBlue,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Commission Tracking',
                        style: TextStyle(
                          fontSize: isMobile ? 20 : 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Calculate and manage employee sales commissions',
                        style: TextStyle(
                          fontSize: isMobile ? 12 : 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showCalculateDialog(context),
                  icon: const Icon(Icons.calculate),
                  label: Text(isMobile ? 'Calculate' : 'Calculate Commissions'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: AppColors.pureWhite,
                  ),
                ),
              ],
            ),

            SizedBox(height: spacing),

            // Summary Cards
            BlocBuilder<CommissionCubit, CommissionState>(
              builder: (context, state) {
                return Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        'Pending / Approved',
                        'ETB ${state.totalPending.toStringAsFixed(2)}',
                        Icons.hourglass_empty,
                        AppColors.warning,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _summaryCard(
                        'Total Paid',
                        'ETB ${state.totalPaid.toStringAsFixed(2)}',
                        Icons.check_circle,
                        AppColors.accentGreen,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _summaryCard(
                        'Records',
                        '${state.commissions.length}',
                        Icons.people,
                        AppColors.primaryBlue,
                      ),
                    ),
                  ],
                );
              },
            ),

            SizedBox(height: spacing),

            // Filter Bar
            Row(
              children: [
                _buildMonthYearPicker(),
                const SizedBox(width: 12),
                BlocBuilder<CommissionCubit, CommissionState>(
                  builder: (context, state) {
                    return PopupMenuButton<CommissionStatus?>(
                      icon: Icon(
                        Icons.filter_list,
                        color: state.filterStatus != null
                            ? AppColors.primaryBlue
                            : AppColors.textSecondary,
                      ),
                      tooltip: 'Filter by status',
                      itemBuilder: (ctx) => [
                        const PopupMenuItem(
                          value: null,
                          child: Text('All Statuses'),
                        ),
                        const PopupMenuItem(
                          value: CommissionStatus.pending,
                          child: Text('Pending'),
                        ),
                        const PopupMenuItem(
                          value: CommissionStatus.approved,
                          child: Text('Approved'),
                        ),
                        const PopupMenuItem(
                          value: CommissionStatus.paid,
                          child: Text('Paid'),
                        ),
                        const PopupMenuItem(
                          value: CommissionStatus.rejected,
                          child: Text('Rejected'),
                        ),
                      ],
                      onSelected: (s) =>
                          context.read<CommissionCubit>().filterByStatus(s),
                    );
                  },
                ),
              ],
            ),

            SizedBox(height: spacing),

            // Commission List
            Expanded(
              child: BlocConsumer<CommissionCubit, CommissionState>(
                listener: (context, state) {
                  if (state.error != null) {
                    motionSnackBarError(context, state.error!);
                    context.read<CommissionCubit>().clearError();
                  }
                },
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.filteredCommissions.isEmpty) {
                    return _buildEmpty(context);
                  }
                  return ListView.builder(
                    itemCount: state.filteredCommissions.length,
                    itemBuilder: (ctx, i) => _buildCard(
                      context,
                      state.filteredCommissions[i],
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

  Widget _summaryCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthYearPicker() {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final years = List.generate(5, (i) => DateTime.now().year - i);

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: _selectedMonth,
              isDense: true,
              items: List.generate(
                12,
                (i) => DropdownMenuItem(value: i + 1, child: Text(months[i])),
              ),
              onChanged: (v) {
                setState(() => _selectedMonth = v!);
                context.read<CommissionCubit>().filterByPeriod(
                  _selectedMonth,
                  _selectedYear,
                );
              },
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: _selectedYear,
              isDense: true,
              items: years
                  .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                  .toList(),
              onChanged: (v) {
                setState(() => _selectedYear = v!);
                context.read<CommissionCubit>().filterByPeriod(
                  _selectedMonth,
                  _selectedYear,
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.payments_outlined, size: 64, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(
            'No commission records found',
            style: TextStyle(fontSize: 18, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            'Click "Calculate Commissions" to generate records for a period.',
            style: TextStyle(fontSize: 14, color: AppColors.textMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _showCalculateDialog(context),
            icon: const Icon(Icons.calculate),
            label: const Text('Calculate Commissions'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: AppColors.pureWhite,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context, CommissionModel c, bool isMobile) {
    final statusColor = _statusColor(c.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: statusColor.withValues(alpha: 0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.person, color: statusColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        c.employeeName ?? c.employeeEmail,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        c.periodLabel,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(c.status, statusColor),
                const SizedBox(width: 8),
                _buildActions(context, c),
              ],
            ),
            const Divider(height: 20),
            Row(
              children: [
                Expanded(
                  child: _infoCol(
                    'Total Sales',
                    'ETB ${c.totalSales.toStringAsFixed(2)}',
                  ),
                ),
                Expanded(
                  child: _infoCol(
                    'Rate',
                    '${c.commissionRate.toStringAsFixed(1)}%',
                  ),
                ),
                Expanded(
                  child: _infoCol(
                    'Commission',
                    'ETB ${c.commissionAmount.toStringAsFixed(2)}',
                  ),
                ),
                Expanded(child: _infoCol('Invoices', '${c.invoiceCount}')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context, CommissionModel c) {
    return PopupMenuButton<String>(
      itemBuilder: (ctx) => [
        if (c.status == CommissionStatus.pending) ...[
          const PopupMenuItem(
            value: 'approve',
            child: Row(
              children: [
                Icon(Icons.check, color: Colors.green, size: 18),
                SizedBox(width: 8),
                Text('Approve'),
              ],
            ),
          ),
          const PopupMenuItem(
            value: 'reject',
            child: Row(
              children: [
                Icon(Icons.close, color: Colors.red, size: 18),
                SizedBox(width: 8),
                Text('Reject'),
              ],
            ),
          ),
        ],
        if (c.status == CommissionStatus.approved)
          const PopupMenuItem(
            value: 'paid',
            child: Row(
              children: [
                Icon(Icons.payments, color: Colors.green, size: 18),
                SizedBox(width: 8),
                Text('Mark as Paid'),
              ],
            ),
          ),
      ],
      onSelected: (action) async {
        switch (action) {
          case 'approve':
            await context.read<CommissionCubit>().approveCommission(c.id);
            if (context.mounted)
              motionSnackBarSuccess(context, 'Commission approved');
            break;
          case 'paid':
            await context.read<CommissionCubit>().markAsPaid(c.id);
            if (context.mounted)
              motionSnackBarSuccess(context, 'Marked as paid');
            break;
          case 'reject':
            _showRejectDialog(context, c);
            break;
        }
      },
    );
  }

  Widget _buildStatusBadge(CommissionStatus status, Color color) {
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
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _infoCol(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Color _statusColor(CommissionStatus s) {
    switch (s) {
      case CommissionStatus.pending:
        return AppColors.warning;
      case CommissionStatus.approved:
        return AppColors.primaryBlue;
      case CommissionStatus.paid:
        return AppColors.accentGreen;
      case CommissionStatus.rejected:
        return AppColors.accentRed;
    }
  }

  void _showCalculateDialog(BuildContext context) {
    int month = _selectedMonth;
    int year = _selectedYear;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.calculate),
            SizedBox(width: 8),
            Text('Calculate Commissions'),
          ],
        ),
        content: Text(
          'This will calculate commissions for all employees based on their invoices.\n\n'
          'Make sure employee commission rates are set in their profiles.\n\n'
          'Period: ${['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][month - 1]} $year',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              // Calculate with empty rates map - data source will use rates from UserModel
              await context.read<CommissionCubit>().calculateForPeriod(
                month,
                year,
                {},
              );
              if (context.mounted) {
                motionSnackBarSuccess(
                  context,
                  'Commissions calculated for ${['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][month - 1]} $year',
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: AppColors.pureWhite,
            ),
            child: const Text('Calculate'),
          ),
        ],
      ),
    );
  }

  void _showRejectDialog(BuildContext context, CommissionModel c) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Commission'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Reason *',
            border: OutlineInputBorder(),
          ),
          maxLines: 2,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              await context.read<CommissionCubit>().rejectCommission(
                c.id,
                controller.text.trim(),
              );
              if (context.mounted)
                motionSnackBarSuccess(context, 'Commission rejected');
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
