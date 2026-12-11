import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_pos/core/constants/colors.dart';
import 'package:nova_pos/feature/discounts/presentation/widgets/apply_discount_dialog.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../discounts/presentation/cubits/discount_cubit.dart';
import '../cubits/pos_cubit.dart';

class CartPanel extends StatelessWidget {
  final List<Map<String, dynamic>> cartItems;
  final Function(String) onRemove;
  final Function(String) onIncrease;
  final Function(String) onDecrease;

  const CartPanel({
    super.key,
    required this.cartItems,
    required this.onRemove,
    required this.onIncrease,
    required this.onDecrease,
  });

  @override
  Widget build(BuildContext context) {
    final spacing = ResponsiveHelper.getResponsiveSpacing(context, 12.0);
    final fontSize = ResponsiveHelper.getResponsiveFontSize(context, 14);
    final titleFontSize = ResponsiveHelper.getResponsiveFontSize(context, 18);

    final posCubit = context.read<PosCubit>();
    final tabIndex = posCubit.state.activeTabIndex;
    final tab = posCubit.state.tabs[tabIndex];

    final subtotal = posCubit.getSubtotal(tabIndex);
    final discountAmount = tab.discountAmount;
    final total = posCubit.getTotal(tabIndex);
    final appliedDiscount = tab.appliedDiscount;

    return Padding(
      padding: EdgeInsets.only(right: spacing),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
          boxShadow: AppColors.cardShadow,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: EdgeInsets.all(spacing),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'Cart Summary',
                maxLines: 1,
                style: AppStyles.logoTitle(context).copyWith(
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: spacing),

            // Cart Items List
            Expanded(
              child: cartItems.isEmpty
                  ? const Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Cart is empty'),
                      ),
                    )
                  : ListView.separated(
                      itemCount: cartItems.length,
                      separatorBuilder: (_, __) => const Divider(),
                      padding: EdgeInsets.only(bottom: spacing),
                      itemBuilder: (context, index) {
                        final item = cartItems[index];
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: spacing / 2),
                          child: Container(
                            padding: EdgeInsets.all(spacing),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(spacing),
                              border: Border.all(color: AppColors.border),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withValues(alpha: 0.05),
                                  blurRadius: 5,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // Item Info
                                Expanded(
                                  flex: 4,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['name'],
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppStyles.bodyLarge.copyWith(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Barcode: ${item['barcode']}',
                                        style: AppStyles.caption.copyWith(
                                          fontSize: 13,
                                        ),
                                      ),
                                      Text(
                                        'Company: ${item['company']}',
                                        style: AppStyles.caption.copyWith(
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Expanded(
                                  flex: 4,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Flexible(
                                        child: IconButton(
                                          icon: Icon(
                                            Icons.remove_circle_outline,
                                            size: 22,
                                          ),
                                          color: Colors.red.shade400,
                                          onPressed: () =>
                                              onDecrease(item['barcode']),
                                          tooltip: 'Decrease',
                                        ),
                                      ),
                                      Flexible(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.grey.shade200,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            '${item['quantity']}',
                                            style: AppStyles.bodyMedium
                                                .copyWith(fontSize: 14),
                                          ),
                                        ),
                                      ),
                                      Flexible(
                                        child: IconButton(
                                          icon: Icon(
                                            Icons.add_circle_outline,
                                            size: 22,
                                          ),
                                          color: Colors.green.shade600,
                                          onPressed: () =>
                                              onIncrease(item['barcode']),
                                          tooltip: 'Increase',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                Expanded(
                                  flex: 2,
                                  child: Text(
                                    '\$${(item['price'] * item['quantity']).toStringAsFixed(2)}',
                                    textAlign: TextAlign.center,
                                    style: AppStyles.bodyLarge.copyWith(
                                      fontSize: 15,
                                      color: AppColors.primaryBlue,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                                Flexible(
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 22,
                                    ),
                                    tooltip: 'Remove',
                                    color: Colors.red,
                                    onPressed: () => onRemove(item['barcode']),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),

            // Total & Checkout
            const Divider(height: 24),

            // Discount Section
            if (appliedDiscount != null) ...[
              Container(
                padding: EdgeInsets.all(spacing),
                decoration: BoxDecoration(
                  gradient: AppColors.successGradient,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.local_offer,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appliedDiscount.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '-\$${discountAmount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 18,
                      ),
                      onPressed: () => posCubit.removeDiscount(tabIndex),
                      tooltip: 'Remove discount',
                    ),
                  ],
                ),
              ),
              SizedBox(height: spacing),
            ],

            // Apply Discount Button
            if (cartItems.isNotEmpty && appliedDiscount == null) ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.local_offer),
                  label: const Text('Apply Discount'),
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (dialogContext) => BlocProvider.value(
                        value: context.read<DiscountCubit>(),
                        child: ApplyDiscountDialog(
                          cartItems: cartItems,
                          subtotal: subtotal,
                          onApplyDiscount: (discount) {
                            double amount = 0.0;

                            if (discount.type.name == 'percentage') {
                              amount = subtotal * (discount.value / 100);
                            } else if (discount.type.name == 'fixedAmount') {
                              amount = discount.value;
                            }

                            posCubit.applyDiscount(tabIndex, discount, amount);
                          },
                        ),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryBlue,
                    side: BorderSide(color: AppColors.primaryBlue),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              SizedBox(height: spacing),
            ],

            // Subtotal (if discount applied)
            if (appliedDiscount != null) ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: spacing),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Subtotal:',
                          style: AppStyles.bodyLarge.copyWith(
                            fontSize: fontSize,
                          ),
                        ),
                      ),
                    ),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '\$${subtotal.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: fontSize,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: spacing / 2),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: spacing),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Discount:',
                          style: AppStyles.bodyLarge.copyWith(
                            fontSize: fontSize,
                          ),
                        ),
                      ),
                    ),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '-\$${discountAmount.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: fontSize,
                            fontWeight: FontWeight.w500,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: spacing / 2),
            ],

            Padding(
              padding: EdgeInsets.symmetric(horizontal: spacing),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Total:',
                        style: AppStyles.bodyLarge.copyWith(
                          fontSize: fontSize + 1,
                        ),
                      ),
                    ),
                  ),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '\$${total.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: fontSize + 2,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.check),
                label: const FittedBox(child: Text('Checkout')),
                onPressed: () {
                  final currentState = context.read<PosCubit>().state;
                  context.read<PosCubit>().checkout(
                    currentState.activeTabIndex,
                    context,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
