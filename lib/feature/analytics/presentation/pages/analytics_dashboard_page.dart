import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../cubits/analytics_cubit.dart';

class AnalyticsDashboardPage extends StatefulWidget {
  const AnalyticsDashboardPage({super.key});

  @override
  State<AnalyticsDashboardPage> createState() => _AnalyticsDashboardPageState();
}

class _AnalyticsDashboardPageState extends State<AnalyticsDashboardPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnalyticsCubit>().loadAnalytics();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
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
                  Icons.analytics,
                  size: isMobile ? 28 : 32,
                  color: AppColors.primaryBlue,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Analytics & Reports',
                        style: TextStyle(
                          fontSize: isMobile ? 20 : 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Business performance insights',
                        style: TextStyle(
                          fontSize: isMobile ? 12 : 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                // Date range picker
                _DateRangePicker(),
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(Icons.refresh, color: AppColors.primaryBlue),
                  tooltip: 'Refresh',
                  onPressed: () =>
                      context.read<AnalyticsCubit>().loadAnalytics(),
                ),
              ],
            ),

            SizedBox(height: spacing),

            // Tabs
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: AppColors.primaryBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                labelColor: AppColors.pureWhite,
                unselectedLabelColor: AppColors.textSecondary,
                tabs: const [
                  Tab(icon: Icon(Icons.bar_chart, size: 18), text: 'Sales'),
                  Tab(
                    icon: Icon(Icons.inventory_2, size: 18),
                    text: 'Inventory',
                  ),
                ],
              ),
            ),

            SizedBox(height: spacing),

            // Tab content
            Expanded(
              child: BlocBuilder<AnalyticsCubit, AnalyticsState>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return TabBarView(
                    controller: _tabController,
                    children: [
                      _SalesTab(
                        state: state,
                        isMobile: isMobile,
                        spacing: spacing,
                      ),
                      _InventoryTab(
                        state: state,
                        isMobile: isMobile,
                        spacing: spacing,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Date Range Picker ─────────────────────────────────────────────────────────

class _DateRangePicker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AnalyticsCubit, AnalyticsState>(
      builder: (context, state) {
        final fmt = DateFormat('MMM dd');
        final label =
            '${fmt.format(state.rangeFrom)} - ${fmt.format(state.rangeTo)}';

        return OutlinedButton.icon(
          onPressed: () async {
            final picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
              initialDateRange: DateTimeRange(
                start: state.rangeFrom,
                end: state.rangeTo,
              ),
            );
            if (picked != null && context.mounted) {
              context.read<AnalyticsCubit>().setDateRange(
                picked.start,
                picked.end,
              );
            }
          },
          icon: const Icon(Icons.calendar_today, size: 16),
          label: Text(label, style: const TextStyle(fontSize: 12)),
        );
      },
    );
  }
}

// ── Sales Tab ─────────────────────────────────────────────────────────────────

class _SalesTab extends StatelessWidget {
  final AnalyticsState state;
  final bool isMobile;
  final double spacing;

  const _SalesTab({
    required this.state,
    required this.isMobile,
    required this.spacing,
  });

  @override
  Widget build(BuildContext context) {
    final s = state.sales;
    final fmt = NumberFormat('#,##0.00');

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // KPI Cards
          Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              _kpiCard(
                'Total Revenue',
                'ETB ${fmt.format(s.totalRevenue)}',
                Icons.attach_money,
                AppColors.accentGreen,
              ),
              _kpiCard(
                'Total Invoices',
                '${s.totalInvoices}',
                Icons.receipt_long,
                AppColors.primaryBlue,
              ),
              _kpiCard(
                'Avg. Order Value',
                'ETB ${fmt.format(s.avgOrderValue)}',
                Icons.trending_up,
                AppColors.accentCyan,
              ),
              _kpiCard(
                'Return Rate',
                '${s.returnRate.toStringAsFixed(1)}%',
                Icons.assignment_return,
                AppColors.accentOrange,
              ),
            ],
          ),

          SizedBox(height: spacing),

          // Revenue by Month
          if (s.revenueByMonth.isNotEmpty) ...[
            _sectionHeader('Revenue by Month'),
            SizedBox(height: spacing / 2),
            _BarChartWidget(
              data: s.revenueByMonth,
              color: AppColors.primaryBlue,
              prefix: 'ETB ',
            ),
            SizedBox(height: spacing),
          ],

          // Top Products
          if (s.topProducts.isNotEmpty) ...[
            _sectionHeader('Top 10 Products by Units Sold'),
            SizedBox(height: spacing / 2),
            ...s.topProducts.entries.take(10).toList().asMap().entries.map((
              entry,
            ) {
              final rank = entry.key + 1;
              final name = entry.value.key;
              final qty = entry.value.value;
              final maxQty = s.topProducts.values.first;
              return _barRow(
                label: '$rank. $name',
                value: qty.toDouble(),
                maxValue: maxQty.toDouble(),
                suffix: ' units',
                color: AppColors.primaryBlue,
              );
            }),
            SizedBox(height: spacing),
          ],

          // Sales by Employee
          if (s.salesByEmployee.isNotEmpty) ...[
            _sectionHeader('Sales by Employee'),
            SizedBox(height: spacing / 2),
            ...s.salesByEmployee.entries.map((e) {
              final maxSales = s.salesByEmployee.values.reduce(
                (a, b) => a > b ? a : b,
              );
              return _barRow(
                label: e.key,
                value: e.value,
                maxValue: maxSales,
                prefix: 'ETB ',
                color: AppColors.accentGreen,
              );
            }),
            SizedBox(height: spacing),
          ],

          // Returns Summary
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionHeader('Returns Summary'),
                SizedBox(height: spacing / 2),
                Row(
                  children: [
                    Expanded(
                      child: _infoTile(
                        'Total Returns',
                        '${s.totalReturns}',
                        Icons.assignment_return,
                        AppColors.accentRed,
                      ),
                    ),
                    Expanded(
                      child: _infoTile(
                        'Returns Amount',
                        'ETB ${fmt.format(s.totalReturnsAmount)}',
                        Icons.money_off,
                        AppColors.accentOrange,
                      ),
                    ),
                    Expanded(
                      child: _infoTile(
                        'Return Rate',
                        '${s.returnRate.toStringAsFixed(1)}%',
                        Icons.percent,
                        AppColors.warning,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: spacing),
        ],
      ),
    );
  }
}

// ── Inventory Tab ─────────────────────────────────────────────────────────────

class _InventoryTab extends StatelessWidget {
  final AnalyticsState state;
  final bool isMobile;
  final double spacing;

  const _InventoryTab({
    required this.state,
    required this.isMobile,
    required this.spacing,
  });

  @override
  Widget build(BuildContext context) {
    final inv = state.inventory;
    final fmt = NumberFormat('#,##0.00');

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // KPI Cards
          Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              _kpiCard(
                'Total Products',
                '${inv.totalProducts}',
                Icons.medication,
                AppColors.primaryBlue,
              ),
              _kpiCard(
                'Inventory Value',
                'ETB ${fmt.format(inv.totalInventoryValue)}',
                Icons.savings,
                AppColors.accentGreen,
              ),
              _kpiCard(
                'Retail Value',
                'ETB ${fmt.format(inv.totalRetailValue)}',
                Icons.store,
                AppColors.accentCyan,
              ),
              _kpiCard(
                'Potential Profit',
                'ETB ${fmt.format(inv.totalRetailValue - inv.totalInventoryValue)}',
                Icons.trending_up,
                AppColors.accentGreen,
              ),
            ],
          ),

          SizedBox(height: spacing),

          // Stock Health
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionHeader('Stock Health'),
                SizedBox(height: spacing / 2),
                Row(
                  children: [
                    Expanded(
                      child: _infoTile(
                        'Out of Stock',
                        '${inv.outOfStockCount}',
                        Icons.remove_shopping_cart,
                        AppColors.accentRed,
                      ),
                    ),
                    Expanded(
                      child: _infoTile(
                        'Low Stock',
                        '${inv.lowStockCount}',
                        Icons.warning_amber,
                        AppColors.warning,
                      ),
                    ),
                    Expanded(
                      child: _infoTile(
                        'Expired Batches',
                        '${inv.expiredBatchCount}',
                        Icons.event_busy,
                        AppColors.accentRed,
                      ),
                    ),
                    Expanded(
                      child: _infoTile(
                        'Expiring Soon',
                        '${inv.nearExpiryBatchCount}',
                        Icons.schedule,
                        AppColors.accentOrange,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: spacing),

          // Stock Health Progress
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionHeader('Stock Status Overview'),
                SizedBox(height: spacing),
                _statusRow(
                  'Good Stock',
                  inv.totalProducts - inv.outOfStockCount - inv.lowStockCount,
                  inv.totalProducts,
                  AppColors.accentGreen,
                ),
                const SizedBox(height: 12),
                _statusRow(
                  'Low Stock',
                  inv.lowStockCount,
                  inv.totalProducts,
                  AppColors.warning,
                ),
                const SizedBox(height: 12),
                _statusRow(
                  'Out of Stock',
                  inv.outOfStockCount,
                  inv.totalProducts,
                  AppColors.accentRed,
                ),
              ],
            ),
          ),

          SizedBox(height: spacing),

          // Stock by Category
          if (inv.stockByCategory.isNotEmpty) ...[
            _sectionHeader('Stock by Category'),
            SizedBox(height: spacing / 2),
            ...inv.stockByCategory.entries.map((e) {
              final maxVal = inv.stockByCategory.values.reduce(
                (a, b) => a > b ? a : b,
              );
              return _barRow(
                label: e.key == 'Uncategorized' ? 'Uncategorized' : e.key,
                value: e.value.toDouble(),
                maxValue: maxVal.toDouble(),
                suffix: ' units',
                color: AppColors.accentCyan,
              );
            }),
          ],

          SizedBox(height: spacing),
        ],
      ),
    );
  }

  Widget _statusRow(String label, int value, int total, Color color) {
    final pct = total > 0 ? value / total : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
            Text(
              '$value / $total (${(pct * 100).toStringAsFixed(0)}%)',
              style: TextStyle(
                fontSize: 12,
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            backgroundColor: AppColors.gray200,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}

// ── Shared Widgets ────────────────────────────────────────────────────────────

Widget _kpiCard(String label, String value, IconData icon, Color color) {
  return Container(
    width: 180,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withValues(alpha: 0.2)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 12),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    ),
  );
}

Widget _sectionHeader(String title) {
  return Text(
    title,
    style: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: AppColors.textPrimary,
    ),
  );
}

Widget _card({required Widget child}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    ),
    child: child,
  );
}

Widget _infoTile(String label, String value, IconData icon, Color color) {
  return Column(
    children: [
      Icon(icon, color: color, size: 24),
      const SizedBox(height: 6),
      Text(
        value,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
      const SizedBox(height: 2),
      Text(
        label,
        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        textAlign: TextAlign.center,
      ),
    ],
  );
}

Widget _barRow({
  required String label,
  required double value,
  required double maxValue,
  String prefix = '',
  String suffix = '',
  required Color color,
}) {
  final pct = maxValue > 0 ? (value / maxValue).clamp(0.0, 1.0) : 0.0;
  return Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 13, color: AppColors.textPrimary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '$prefix${value % 1 == 0 ? value.toInt() : value.toStringAsFixed(0)}$suffix',
                style: TextStyle(
                  fontSize: 13,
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
              value: pct,
              backgroundColor: AppColors.gray200,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
            ),
          ),
        ],
      ),
    ),
  );
}

// ── Bar Chart Widget ──────────────────────────────────────────────────────────

class _BarChartWidget extends StatelessWidget {
  final Map<String, double> data;
  final Color color;
  final String prefix;

  const _BarChartWidget({
    required this.data,
    required this.color,
    this.prefix = '',
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox.shrink();

    final maxVal = data.values.reduce((a, b) => a > b ? a : b);
    final fmt = NumberFormat('#,##0');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: data.entries.map((e) {
          final pct = maxVal > 0 ? (e.value / maxVal).clamp(0.0, 1.0) : 0.0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                SizedBox(
                  width: 70,
                  child: Text(
                    e.key.substring(e.key.length - 7),
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: pct,
                      backgroundColor: AppColors.gray100,
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                      minHeight: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 80,
                  child: Text(
                    '$prefix${fmt.format(e.value)}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
