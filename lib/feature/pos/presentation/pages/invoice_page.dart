import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_pos/core/constants/colors.dart';
import 'package:nova_pos/core/theme/text_styles.dart';
import 'package:nova_pos/core/responsive/responsive_layout.dart';
import 'package:nova_pos/feature/pos/presentation/cubits/invoice_cubit.dart';
import '../../data/models/invoice_model.dart';
import '../cubits/invoice_state.dart';
import '../widgets/search_input.dart';
import '../widgets/stock_conflict_indicator.dart';

class InvoicePage extends StatefulWidget {
  const InvoicePage({super.key});

  @override
  State<InvoicePage> createState() => _InvoicePageState();
}

class _InvoicePageState extends State<InvoicePage> {
  @override
  void initState() {
    super.initState();
    debugPrint('🔵 InvoicePage: Initializing...');
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        debugPrint('📡 InvoicePage: Forcing initialization...');
        await context.read<InvoiceCubit>().initializeInvoices();
        debugPrint('✅ InvoicePage: Initialization complete');
      } catch (e) {
        debugPrint('❌ InvoicePage: Initialization error: $e');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final spacing = ResponsiveHelper.getResponsiveSpacing(context, 8);
    final isMobile = ResponsiveHelper.isMobile(context);
    final isTablet = ResponsiveHelper.isTablet(context);
    final crossAxisCount = isMobile
        ? 1
        : isTablet
        ? 2
        : 3;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: BlocBuilder<InvoiceCubit, InvoiceState>(
          builder: (context, state) {
            print(
              '📊 InvoicePage: Displaying ${state.filteredInvoices.length} invoices',
            );
            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.all(spacing),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: SearchInput(
                          hintText: "Search invoices...",
                          controller: state.searchController,
                          onChanged: (val) => context
                              .read<InvoiceCubit>()
                              .updateSearchQuery(val),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.borderGray),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: DropdownButtonHideUnderline(
                            child: FittedBox(
                              child: DropdownButton<String>(
                                hint: Text(
                                  'Sort invoices by...',
                                  style: AppStyles.bodyMedium.copyWith(
                                    color: AppColors.primaryBlue,
                                  ),
                                ),
                                value: state.sortBy,
                                onChanged: (val) => context
                                    .read<InvoiceCubit>()
                                    .updateSortBy(val!),
                                icon: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: AppColors.textGray,
                                ),
                                dropdownColor: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                style: AppStyles.bodyMedium.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                                isDense: true,
                                items: const [
                                  DropdownMenuItem(
                                    value: 'Date Desc',
                                    child: Text('Date ↓'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Date Asc',
                                    child: Text('Date ↑'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Total Desc',
                                    child: Text('Total ↓'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Total Asc',
                                    child: Text('Total ↑'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Padding(
                          padding: EdgeInsets.all(spacing),
                          child: state.filteredInvoices.isEmpty
                              ? Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.receipt_long,
                                        size: 64,
                                        color: AppColors.textGray.withOpacity(
                                          0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'No Invoices',
                                        style: AppStyles.heading3.copyWith(
                                          color: AppColors.textGray,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Create your first invoice by adding items and clicking checkout',
                                        style: AppStyles.bodyMedium.copyWith(
                                          color: AppColors.textGray,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                )
                              : GridView.builder(
                                  itemCount: state.filteredInvoices.length,
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: crossAxisCount,
                                        crossAxisSpacing: spacing,
                                        mainAxisSpacing: spacing,
                                        childAspectRatio: 1.3,
                                      ),
                                  itemBuilder: (_, index) {
                                    final invoice =
                                        state.filteredInvoices[index];
                                    return Card(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 3,
                                      color: AppColors.surface,
                                      child: Padding(
                                        padding: EdgeInsets.all(spacing),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Text(
                                              invoice.id,
                                              style: AppStyles.heading3,
                                            ),
                                            SizedBox(height: spacing / 2),
                                            Text(
                                              'Date: ${invoice.date.toLocal().toIso8601String().split('T')[0]}',
                                              style: AppStyles.caption,
                                            ),
                                            SizedBox(height: spacing / 2),
                                            Text(
                                              'Items: ${invoice.products.length}',
                                              style: AppStyles.caption,
                                            ),
                                            SizedBox(height: spacing / 2),
                                            Text(
                                              'Total: \$${invoice.total.toStringAsFixed(2)}',
                                              style: AppStyles.bodyLarge
                                                  .copyWith(
                                                    color:
                                                        AppColors.primaryBlue,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                            const Spacer(),
                                            SizedBox(
                                              width: double.infinity,
                                              child: ElevatedButton.icon(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor:
                                                      AppColors.primaryBlue,
                                                  foregroundColor:
                                                      AppColors.pureWhite,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  ),
                                                ),
                                                onPressed: () {
                                                  if (ResponsiveHelper.isMobile(
                                                        context,
                                                      ) ||
                                                      ResponsiveHelper.isTablet(
                                                        context,
                                                      )) {
                                                    _showInvoiceBottomSheet(
                                                      context,
                                                      invoice,
                                                      spacing,
                                                    );
                                                  } else {
                                                    context
                                                        .read<InvoiceCubit>()
                                                        .selectInvoice(invoice);
                                                  }
                                                },
                                                icon: const Icon(
                                                  Icons.receipt_long,
                                                  size: 18,
                                                ),
                                                label: const Text("Details"),
                                              ),
                                            ),
                                            BlocBuilder<
                                              InvoiceCubit,
                                              InvoiceState
                                            >(
                                              builder: (context, state) {
                                                return Align(
                                                  alignment:
                                                      Alignment.bottomRight,
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      StockConflictBadge(
                                                        invoice: invoice,
                                                      ),
                                                      Tooltip(
                                                        message: invoice
                                                                .isSynced
                                                            ? "Synced"
                                                            : "Not Synced",
                                                        child: Icon(
                                                          state
                                                                  .allInvoices[
                                                                      index]
                                                                  .isSynced
                                                              ? Icons.sync
                                                              : Icons
                                                                    .sync_disabled,
                                                          color: invoice
                                                                  .isSynced
                                                              ? AppColors
                                                                    .accentGreen
                                                              : AppColors
                                                                    .accentRed,
                                                          size: 24,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ),
                      if (!isMobile && state.selectedInvoice != null)
                        _buildInvoiceDetailPanel(
                          context,
                          spacing,
                          isTablet,
                          state.selectedInvoice!,
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildInvoiceDetailPanel(
    BuildContext context,
    double spacing,
    bool isTablet,
    InvoiceModel invoice,
  ) {
    return Container(
      width: isTablet ? 280 : 350,
      margin: EdgeInsets.symmetric(horizontal: spacing, vertical: spacing),
      padding: EdgeInsets.all(spacing),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text('Invoice: ${invoice.id}', style: AppStyles.heading3),
          const SizedBox(height: 4),
          Text(
            'Date: ${invoice.date.toLocal().toIso8601String().split('T')[0]}',
            style: AppStyles.caption,
          ),
          StockConflictBanner(invoice: invoice),
          const SizedBox(height: 12),
          Text(
            'Items:',
            style: AppStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              itemCount: invoice.products.length,
              itemBuilder: (_, index) {
                final product = invoice.products[index];
                return Padding(
                  padding: EdgeInsets.symmetric(vertical: spacing / 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        flex: 2,
                        child: Text(
                          product.name,
                          style: AppStyles.bodyMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Flexible(
                        child: Text(
                          '${product.quantity} x \$${product.price.toStringAsFixed(2)}',
                          style: AppStyles.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const Divider(height: 24),
          Text(
            'Total: \$${invoice.total.toStringAsFixed(2)}',
            style: AppStyles.bodyLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primaryBlue,
            ),
          ),
        ],
      ),
    );
  }

  void _showInvoiceBottomSheet(
    BuildContext context,
    InvoiceModel invoice,
    double spacing,
  ) {
    showModalBottomSheet(
      backgroundColor: AppColors.background,
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        final isTablet = ResponsiveHelper.isTablet(context);
        final screenHeight = MediaQuery.of(context).size.height;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: spacing),
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: 0,
                maxHeight: screenHeight * 0.9,
              ),
              child: _buildInvoiceDetailPanel(
                context,
                spacing,
                isTablet,
                invoice,
              ),
            ),
          ),
        );
      },
    );
  }
}
