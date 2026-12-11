import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../cubits/inventory_alerts_cubit.dart';
import '../cubits/inventory_alerts_state.dart';

/// Dashboard widget showing inventory alerts (low stock + expiry)
class InventoryAlertsWidget extends StatelessWidget {
  final VoidCallback? onViewAllAlerts;

  const InventoryAlertsWidget({super.key, this.onViewAllAlerts});

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);

    return BlocBuilder<InventoryAlertsCubit, InventoryAlertsState>(
      builder: (context, state) {
        if (state.isLoading) {
          return _buildLoadingCard(context);
        }

        final hasAlerts = state.totalAlerts > 0;

        return Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hasAlerts ? Colors.orange.shade200 : AppColors.border,
              width: hasAlerts ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: EdgeInsets.all(isMobile ? 12 : 16),
                decoration: BoxDecoration(
                  color: hasAlerts
                      ? Colors.orange.shade50
                      : Colors.grey.shade50,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      hasAlerts
                          ? Icons.warning_amber_rounded
                          : Icons.check_circle_outline,
                      color: hasAlerts ? Colors.orange : Colors.green,
                      size: isMobile ? 24 : 28,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Inventory Alerts',
                            style: TextStyle(
                              fontSize: isMobile ? 16 : 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade800,
                            ),
                          ),
                          if (!hasAlerts)
                            Text(
                              'All systems normal',
                              style: TextStyle(
                                fontSize: isMobile ? 12 : 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (hasAlerts)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${state.totalAlerts}',
                          style: TextStyle(
                            color: AppColors.surface,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Alert Details
              if (hasAlerts)
                Padding(
                  padding: EdgeInsets.all(isMobile ? 12 : 16),
                  child: Column(
                    children: [
                      // Critical Alerts
                      if (state.criticalAlerts > 0) ...[
                        _buildAlertRow(
                          context,
                          icon: Icons.error_outline,
                          iconColor: Colors.red,
                          title: 'Critical',
                          subtitle:
                              '${state.outOfStockProducts.length} out of stock, ${state.expiredBatches.length} expired',
                          count: state.criticalAlerts,
                          isMobile: isMobile,
                        ),
                        const Divider(height: 24),
                      ],

                      // Warning Alerts
                      if (state.warningAlerts > 0)
                        _buildAlertRow(
                          context,
                          icon: Icons.warning_amber_outlined,
                          iconColor: Colors.orange,
                          title: 'Warnings',
                          subtitle:
                              '${state.lowStockProducts.length} low stock, ${state.nearExpiryBatches.length} expiring soon',
                          count: state.warningAlerts,
                          isMobile: isMobile,
                        ),

                      const SizedBox(height: 16),

                      // View All Button
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: onViewAllAlerts,
                          icon: const Icon(Icons.list_alt),
                          label: const Text('View All Alerts'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else
                Padding(
                  padding: EdgeInsets.all(isMobile ? 12 : 16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: isMobile ? 20 : 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'No inventory issues detected',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: isMobile ? 14 : 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoadingCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: const Center(child: CircularProgressIndicator()),
    );
  }

  Widget _buildAlertRow(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required int count,
    required bool isMobile,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor, size: isMobile ? 20 : 24),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: isMobile ? 14 : 16,
                  fontWeight: FontWeight.bold,
                  color: iconColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: isMobile ? 12 : 14,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              color: iconColor,
              fontWeight: FontWeight.bold,
              fontSize: isMobile ? 14 : 16,
            ),
          ),
        ),
      ],
    );
  }
}
