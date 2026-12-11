import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/widgets/toast_helper.dart';
import '../../data/models/discount_model.dart';
import '../cubits/discount_cubit.dart';
import '../cubits/discount_state.dart';
import '../widgets/discount_details_dialog.dart';
import 'create_discount_page.dart';
import 'discount_analytics_page.dart';

class DiscountManagementPage extends StatefulWidget {
  const DiscountManagementPage({super.key});

  @override
  State<DiscountManagementPage> createState() => _DiscountManagementPageState();
}

class _DiscountManagementPageState extends State<DiscountManagementPage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<DiscountCubit>().loadDiscounts();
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.primaryBlue,
        title: const Text('Discount Management'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: () => _navigateToAnalytics(context),
            tooltip: 'Analytics',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<DiscountCubit>().loadDiscounts(),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: BlocConsumer<DiscountCubit, DiscountState>(
        listener: (context, state) {
          if (state.error != null) {
            motionSnackBarError(context, state.error!);
          }
        },
        builder: (context, state) {
          if (state.isLoading && state.discounts.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              // Search and Filters
              _buildSearchAndFilters(context, state, spacing, isMobile),

              // Statistics Cards
              _buildStatistics(state, spacing, isMobile),

              // Discounts List
              Expanded(
                child: state.filteredDiscounts.isEmpty
                    ? _buildEmptyState()
                    : _buildDiscountsList(state, spacing, isMobile),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _navigateToCreateDiscount(context),
        backgroundColor: AppColors.primaryBlue,
        icon: const Icon(Icons.add),
        label: Text(isMobile ? 'New' : 'New Discount'),
      ),
    );
  }

  Widget _buildSearchAndFilters(
    BuildContext context,
    DiscountState state,
    double spacing,
    bool isMobile,
  ) {
    return Container(
      padding: EdgeInsets.all(spacing),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search Bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search by name, description, or code...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        context.read<DiscountCubit>().searchDiscounts('');
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              filled: true,
              fillColor: AppColors.gray100,
            ),
            onChanged: (value) {
              context.read<DiscountCubit>().searchDiscounts(value);
            },
          ),

          SizedBox(height: spacing),

          // Filters Row
          if (isMobile)
            Column(
              children: [
                _buildTypeFilter(context, state),
                SizedBox(height: spacing / 2),
                _buildScopeFilter(context, state),
                SizedBox(height: spacing / 2),
                _buildStatusFilter(context, state),
              ],
            )
          else
            Row(
              children: [
                Expanded(child: _buildTypeFilter(context, state)),
                SizedBox(width: spacing),
                Expanded(child: _buildScopeFilter(context, state)),
                SizedBox(width: spacing),
                Expanded(child: _buildStatusFilter(context, state)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildTypeFilter(BuildContext context, DiscountState state) {
    return DropdownButtonFormField<String>(
      value: state.selectedFilter ?? 'all',
      decoration: InputDecoration(
        labelText: 'Type',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: [
        const DropdownMenuItem(value: 'all', child: Text('All Types')),
        ...DiscountType.values.map((type) {
          return DropdownMenuItem(value: type.name, child: Text(type.label));
        }),
      ],
      onChanged: (value) {
        context.read<DiscountCubit>().filterByType(value);
      },
    );
  }

  Widget _buildScopeFilter(BuildContext context, DiscountState state) {
    return DropdownButtonFormField<String>(
      value: state.selectedScope ?? 'all',
      decoration: InputDecoration(
        labelText: 'Scope',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: [
        const DropdownMenuItem(value: 'all', child: Text('All Scopes')),
        ...DiscountScope.values.map((scope) {
          return DropdownMenuItem(value: scope.name, child: Text(scope.label));
        }),
      ],
      onChanged: (value) {
        context.read<DiscountCubit>().filterByScope(value);
      },
    );
  }

  Widget _buildStatusFilter(BuildContext context, DiscountState state) {
    return DropdownButtonFormField<String>(
      value: state.selectedStatus ?? 'all',
      decoration: InputDecoration(
        labelText: 'Status',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: const [
        DropdownMenuItem(value: 'all', child: Text('All Status')),
        DropdownMenuItem(value: 'active', child: Text('Active')),
        DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
        DropdownMenuItem(value: 'expired', child: Text('Expired')),
      ],
      onChanged: (value) {
        context.read<DiscountCubit>().filterByStatus(value);
      },
    );
  }

  Widget _buildStatistics(DiscountState state, double spacing, bool isMobile) {
    final stats = state.statistics;
    final total = stats['total'] ?? 0;
    final active = stats['active'] ?? 0;
    final totalUses = stats['totalUses'] ?? 0;
    final totalAmount = stats['totalDiscountAmount'] ?? 0.0;

    return Container(
      padding: EdgeInsets.all(spacing),
      child: isMobile
          ? Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Total',
                        total.toString(),
                        Icons.discount,
                        AppColors.primaryBlue,
                      ),
                    ),
                    SizedBox(width: spacing),
                    Expanded(
                      child: _buildStatCard(
                        'Active',
                        active.toString(),
                        Icons.check_circle,
                        AppColors.accentGreen,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: spacing),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        'Used',
                        totalUses.toString(),
                        Icons.shopping_cart,
                        AppColors.accentOrange,
                      ),
                    ),
                    SizedBox(width: spacing),
                    Expanded(
                      child: _buildStatCard(
                        'Total Saved',
                        'ETB ${totalAmount.toStringAsFixed(2)}',
                        Icons.savings,
                        Colors.purple,
                      ),
                    ),
                  ],
                ),
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total Discounts',
                    total.toString(),
                    Icons.discount,
                    AppColors.primaryBlue,
                  ),
                ),
                SizedBox(width: spacing),
                Expanded(
                  child: _buildStatCard(
                    'Active',
                    active.toString(),
                    Icons.check_circle,
                    AppColors.accentGreen,
                  ),
                ),
                SizedBox(width: spacing),
                Expanded(
                  child: _buildStatCard(
                    'Total Uses',
                    totalUses.toString(),
                    Icons.shopping_cart,
                    AppColors.accentOrange,
                  ),
                ),
                SizedBox(width: spacing),
                Expanded(
                  child: _buildStatCard(
                    'Total Saved',
                    'ETB ${totalAmount.toStringAsFixed(2)}',
                    Icons.savings,
                    Colors.purple,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscountsList(
    DiscountState state,
    double spacing,
    bool isMobile,
  ) {
    return ListView.builder(
      padding: EdgeInsets.all(spacing),
      itemCount: state.filteredDiscounts.length,
      itemBuilder: (context, index) {
        final discount = state.filteredDiscounts[index];
        return _buildDiscountCard(discount, spacing, isMobile);
      },
    );
  }

  Widget _buildDiscountCard(
    DiscountModel discount,
    double spacing,
    bool isMobile,
  ) {
    final isActive = discount.isActive && discount.isValid;

    return Card(
      margin: EdgeInsets.only(bottom: spacing),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: () => _showDiscountDetails(discount),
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
                      color: isActive
                          ? AppColors.successBackground
                          : AppColors.gray200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.local_offer,
                      color: isActive
                          ? AppColors.accentGreen
                          : AppColors.textMuted,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          discount.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          discount.valueDisplay,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.primaryBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(discount),
                  const SizedBox(width: 8),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert),
                    onSelected: (value) => _handleMenuAction(value, discount),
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
                        value: discount.isActive ? 'deactivate' : 'activate',
                        child: Row(
                          children: [
                            Icon(
                              discount.isActive
                                  ? Icons.toggle_off
                                  : Icons.toggle_on,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(discount.isActive ? 'Deactivate' : 'Activate'),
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
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Description
              Text(
                discount.description,
                style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 12),

              // Details Grid
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  _buildDetailChip(
                    Icons.category,
                    discount.type.label,
                    AppColors.primaryBlue,
                  ),
                  _buildDetailChip(
                    Icons.api,
                    discount.scope.label,
                    Colors.purple,
                  ),
                  if (discount.code != null)
                    _buildDetailChip(
                      Icons.qr_code,
                      'Code: ${discount.code}',
                      Colors.orange,
                    ),
                  _buildDetailChip(
                    Icons.calendar_today,
                    _formatDateRange(discount),
                    Colors.green,
                  ),
                  if (discount.maxTotalUses != null)
                    _buildDetailChip(
                      Icons.shopping_cart,
                      '${discount.currentUses}/${discount.maxTotalUses} used',
                      Colors.red,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(DiscountModel discount) {
    Color color;
    String text;

    if (!discount.isActive) {
      color = Colors.grey;
      text = 'Inactive';
    } else if (!discount.isValid) {
      color = Colors.red;
      text = 'Expired';
    } else {
      color = Colors.green;
      text = 'Active';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildDetailChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.discount_outlined, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No discounts available',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first discount to get started',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  String _formatDateRange(DiscountModel discount) {
    final from = '${discount.validFrom.day}/${discount.validFrom.month}';
    final to = '${discount.validTo.day}/${discount.validTo.month}';
    return '$from - $to';
  }

  void _handleMenuAction(String action, DiscountModel discount) {
    switch (action) {
      case 'edit':
        _navigateToEditDiscount(discount);
        break;
      case 'activate':
        _activateDiscount(discount);
        break;
      case 'deactivate':
        _deactivateDiscount(discount);
        break;
      case 'delete':
        _confirmDelete(discount);
        break;
    }
  }

  void _activateDiscount(DiscountModel discount) {
    context.read<DiscountCubit>().activateDiscount(discount.id);
    motionSnackBarSuccess(context, 'Discount activated');
  }

  void _deactivateDiscount(DiscountModel discount) {
    context.read<DiscountCubit>().deactivateDiscount(discount.id);
    motionSnackBarSuccess(context, 'Discount deactivated');
  }

  void _confirmDelete(DiscountModel discount) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Discount'),
        content: Text(
          'Are you sure you want to delete "${discount.name}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<DiscountCubit>().deleteDiscount(discount.id);
              motionSnackBarSuccess(context, 'Discount deleted');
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

  void _showDiscountDetails(DiscountModel discount) {
    showDialog(
      context: context,
      builder: (context) => DiscountDetailsDialog(discount: discount),
    );
  }

  void _navigateToAnalytics(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const DiscountAnalyticsPage()),
    );
  }

  void _navigateToCreateDiscount(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CreateDiscountPage()),
    );
  }

  void _navigateToEditDiscount(DiscountModel discount) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateDiscountPage(discount: discount),
      ),
    );
  }
}
