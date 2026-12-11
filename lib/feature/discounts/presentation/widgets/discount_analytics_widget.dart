import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/modern_card.dart';
import '../../data/models/discount_model.dart';
import '../cubits/discount_cubit.dart';
import '../cubits/discount_state.dart';

/// Widget displaying discount analytics and statistics
class DiscountAnalyticsWidget extends StatelessWidget {
  const DiscountAnalyticsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DiscountCubit, DiscountState>(
      builder: (context, state) {
        if (state.isLoading && state.discounts.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final analytics = _calculateAnalytics(state.discounts);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(Icons.analytics, size: 32, color: AppColors.primaryBlue),
                  const SizedBox(width: 12),
                  Text(
                    'Discount Analytics',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Summary Cards
              Row(
                children: [
                  Expanded(
                    child: GradientStatCard(
                      title: 'Total Discounts',
                      value: '${analytics.totalDiscounts}',
                      icon: Icons.local_offer,
                      gradient: AppColors.primaryGradient,
                      subtitle: '${analytics.activeDiscounts} active',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GradientStatCard(
                      title: 'Total Usage',
                      value: '${analytics.totalUsage}',
                      icon: Icons.shopping_cart,
                      gradient: AppColors.successGradient,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: GradientStatCard(
                      title: 'Expiring Soon',
                      value: '${analytics.expiringSoon}',
                      icon: Icons.warning_amber,
                      gradient: AppColors.warningGradient,
                      subtitle: 'Within 7 days',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: GradientStatCard(
                      title: 'Inactive',
                      value: '${analytics.inactiveDiscounts}',
                      icon: Icons.block,
                      gradient: LinearGradient(
                        colors: [AppColors.textSecondary, AppColors.textMuted],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Discount by Type
              ModernCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlueLight.withValues(
                              alpha: 0.1,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.pie_chart,
                            color: AppColors.primaryBlue,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Discounts by Type',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ...analytics.byType.entries.map((entry) {
                      return _buildStatRow(
                        entry.key.label,
                        entry.value,
                        analytics.totalDiscounts,
                        _getTypeColor(entry.key),
                      );
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Discount by Scope
              ModernCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.accentGreen.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.category,
                            color: AppColors.accentGreen,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Discounts by Scope',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ...analytics.byScope.entries.map((entry) {
                      return _buildStatRow(
                        entry.key.label,
                        entry.value,
                        analytics.totalDiscounts,
                        _getScopeColor(entry.key),
                      );
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Most Used Discounts
              ModernCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.accentCyan.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.trending_up,
                            color: AppColors.accentCyan,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Most Used Discounts',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (analytics.mostUsed.isEmpty)
                      Center(
                        child: Padding(
                          padding: EdgeInsets.all(20.0),
                          child: Text(
                            'No usage data yet',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ),
                      )
                    else
                      ...analytics.mostUsed.take(5).map((discount) {
                        return _buildDiscountUsageRow(discount);
                      }),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Expiring Soon List
              if (analytics.expiringSoonList.isNotEmpty)
                ModernCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.warning.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.schedule,
                              color: AppColors.warning,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Expiring Soon',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      ...analytics.expiringSoonList.map((discount) {
                        final daysLeft = discount.validTo
                            .difference(DateTime.now())
                            .inDays;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.warningLight,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.local_offer,
                                  color: AppColors.warning,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      discount.name,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      'Expires: ${DateFormat('MMM dd, yyyy').format(discount.validTo)}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: daysLeft <= 2
                                      ? AppColors.errorLight
                                      : AppColors.warningLight,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '$daysLeft ${daysLeft == 1 ? 'day' : 'days'}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: daysLeft <= 2
                                        ? AppColors.error
                                        : AppColors.warning,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatRow(String label, int count, int total, Color color) {
    final percentage = total > 0
        ? (count / total * 100).toStringAsFixed(1)
        : '0.0';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '$count ($percentage%)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: total > 0 ? count / total : 0,
              backgroundColor: AppColors.gray200,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiscountUsageRow(DiscountModel discount) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: AppColors.successGradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.local_offer,
              color: AppColors.pureWhite,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  discount.name,
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  discount.type.label,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.successLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${discount.currentUses} uses',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppColors.success,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getTypeColor(DiscountType type) {
    switch (type) {
      case DiscountType.percentage:
        return AppColors.primaryBlue;
      case DiscountType.fixedAmount:
        return AppColors.accentGreen;
      case DiscountType.bogo:
        return AppColors.accentOrange;
      case DiscountType.buyXGetY:
        return AppColors.accentCyan;
      case DiscountType.bundle:
        return AppColors.secondaryPurple;
    }
  }

  Color _getScopeColor(DiscountScope scope) {
    switch (scope) {
      case DiscountScope.product:
        return AppColors.primaryBlue;
      case DiscountScope.category:
        return AppColors.accentGreen;
      case DiscountScope.cart:
        return AppColors.accentOrange;
      case DiscountScope.customer:
        return AppColors.secondaryPurple;
    }
  }

  DiscountAnalytics _calculateAnalytics(List<DiscountModel> discounts) {
    final now = DateTime.now();
    final sevenDaysFromNow = now.add(const Duration(days: 7));

    final analytics = DiscountAnalytics(
      totalDiscounts: discounts.length,
      activeDiscounts: discounts.where((d) => d.isActive).length,
      inactiveDiscounts: discounts.where((d) => !d.isActive).length,
      totalUsage: discounts.fold(0, (sum, d) => sum + d.currentUses),
      expiringSoon: discounts
          .where(
            (d) =>
                d.isActive &&
                d.validTo.isAfter(now) &&
                d.validTo.isBefore(sevenDaysFromNow),
          )
          .length,
      byType: {},
      byScope: {},
      mostUsed: [],
      expiringSoonList: [],
    );

    // Count by type
    for (var type in DiscountType.values) {
      analytics.byType[type] = discounts.where((d) => d.type == type).length;
    }

    // Count by scope
    for (var scope in DiscountScope.values) {
      analytics.byScope[scope] = discounts
          .where((d) => d.scope == scope)
          .length;
    }

    // Most used (sorted by usage)
    analytics.mostUsed = List.from(discounts)
      ..sort((a, b) => b.currentUses.compareTo(a.currentUses));

    // Expiring soon list
    analytics.expiringSoonList =
        discounts
            .where(
              (d) =>
                  d.isActive &&
                  d.validTo.isAfter(now) &&
                  d.validTo.isBefore(sevenDaysFromNow),
            )
            .toList()
          ..sort((a, b) => a.validTo.compareTo(b.validTo));

    return analytics;
  }
}

/// Data class for discount analytics
class DiscountAnalytics {
  final int totalDiscounts;
  final int activeDiscounts;
  final int inactiveDiscounts;
  final int totalUsage;
  final int expiringSoon;
  final Map<DiscountType, int> byType;
  final Map<DiscountScope, int> byScope;
  List<DiscountModel> mostUsed;
  List<DiscountModel> expiringSoonList;

  DiscountAnalytics({
    required this.totalDiscounts,
    required this.activeDiscounts,
    required this.inactiveDiscounts,
    required this.totalUsage,
    required this.expiringSoon,
    required this.byType,
    required this.byScope,
    required this.mostUsed,
    required this.expiringSoonList,
  });
}
