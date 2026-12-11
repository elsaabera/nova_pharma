import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/app_logger.dart';
import '../../data/models/discount_model.dart';
import '../cubits/discount_cubit.dart';
import '../cubits/discount_state.dart';

/// Dialog for applying discounts to cart
class ApplyDiscountDialog extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  final double subtotal;
  final Function(DiscountModel discount) onApplyDiscount;

  const ApplyDiscountDialog({
    super.key,
    required this.cartItems,
    required this.subtotal,
    required this.onApplyDiscount,
  });

  @override
  State<ApplyDiscountDialog> createState() => _ApplyDiscountDialogState();
}

class _ApplyDiscountDialogState extends State<ApplyDiscountDialog> {
  final _codeController = TextEditingController();
  DiscountModel? _selectedDiscount;
  bool _isSearching = false;
  String? _errorMessage;

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _searchByCode() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter a discount code';
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _errorMessage = null;
    });

    try {
      final discountCubit = context.read<DiscountCubit>();
      final discount = await discountCubit.getDiscountByCode(code);

      if (discount == null) {
        setState(() {
          _errorMessage = 'Invalid discount code';
          _selectedDiscount = null;
        });
      } else if (!discount.isActive) {
        setState(() {
          _errorMessage = 'This discount is no longer active';
          _selectedDiscount = null;
        });
      } else if (!_isDiscountValid(discount)) {
        setState(() {
          _errorMessage = _getInvalidReason(discount);
          _selectedDiscount = null;
        });
      } else {
        setState(() {
          _selectedDiscount = discount;
          _errorMessage = null;
        });
      }
    } catch (e) {
      AppLogger.error('Error searching discount', error: e);
      setState(() {
        _errorMessage = 'Error searching discount';
        _selectedDiscount = null;
      });
    } finally {
      setState(() {
        _isSearching = false;
      });
    }
  }

  bool _isDiscountValid(DiscountModel discount) {
    final now = DateTime.now();

    // Check if discount is expired
    if (now.isAfter(discount.validTo)) {
      return false;
    }

    // Check if discount hasn't started yet
    if (now.isBefore(discount.validFrom)) {
      return false;
    }

    // Check minimum purchase
    if (discount.minPurchaseAmount != null &&
        widget.subtotal < discount.minPurchaseAmount!) {
      return false;
    }

    // Check usage limit
    if (discount.maxTotalUses != null &&
        discount.currentUses >= discount.maxTotalUses!) {
      return false;
    }

    return true;
  }

  String _getInvalidReason(DiscountModel discount) {
    final now = DateTime.now();

    if (now.isAfter(discount.validTo)) {
      return 'This discount has expired';
    }

    if (now.isBefore(discount.validFrom)) {
      return 'This discount is not yet valid';
    }

    if (discount.minPurchaseAmount != null &&
        widget.subtotal < discount.minPurchaseAmount!) {
      return 'Minimum purchase of \$${discount.minPurchaseAmount!.toStringAsFixed(2)} required';
    }

    if (discount.maxTotalUses != null &&
        discount.currentUses >= discount.maxTotalUses!) {
      return 'This discount has reached its usage limit';
    }

    return 'This discount cannot be applied';
  }

  double _calculateDiscountAmount(DiscountModel discount) {
    switch (discount.type) {
      case DiscountType.percentage:
        return widget.subtotal * (discount.value / 100);

      case DiscountType.fixedAmount:
        return discount.value;

      case DiscountType.bogo:
      case DiscountType.buyXGetY:
      case DiscountType.bundle:
        // These require product-level logic
        return 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 500,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Apply Discount',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Discount Code Input
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _codeController,
                    decoration: InputDecoration(
                      labelText: 'Discount Code',
                      hintText: 'Enter discount code',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      errorText: _errorMessage,
                    ),
                    textCapitalization: TextCapitalization.characters,
                    onSubmitted: (_) => _searchByCode(),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _isSearching ? null : _searchByCode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: AppColors.pureWhite,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                  ),
                  child: _isSearching
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Search'),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Selected Discount Preview
            if (_selectedDiscount != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppColors.successGradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.success.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.local_offer,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedDiscount!.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                _selectedDiscount!.description,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: Colors.white54),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Subtotal:',
                          style: TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '\$${widget.subtotal.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Discount (${_selectedDiscount!.type == DiscountType.percentage ? '${_selectedDiscount!.value}%' : '\$${_selectedDiscount!.value}'}):',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '-\$${_calculateDiscountAmount(_selectedDiscount!).toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Divider(color: Colors.white54),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Final Total:',
                          style: TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '\$${(widget.subtotal - _calculateDiscountAmount(_selectedDiscount!)).toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Apply Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    widget.onApplyDiscount(_selectedDiscount!);
                    Navigator.pop(context);
                  },
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Apply Discount'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                    foregroundColor: AppColors.pureWhite,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],

            // Available Discounts (Browse)
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            const Text(
              'Available Discounts',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            BlocBuilder<DiscountCubit, DiscountState>(
              builder: (context, state) {
                final availableDiscounts = state.discounts
                    .where(
                      (d) =>
                          d.isActive &&
                          _isDiscountValid(d) &&
                          (d.type == DiscountType.percentage ||
                              d.type == DiscountType.fixedAmount),
                    )
                    .toList();

                if (availableDiscounts.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text('No available discounts'),
                    ),
                  );
                }

                return Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: availableDiscounts.length,
                    itemBuilder: (context, index) {
                      final discount = availableDiscounts[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.success,
                                  AppColors.accentCyan,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.local_offer,
                              color: AppColors.pureWhite,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            discount.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            discount.code ?? 'No code',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          trailing: Text(
                            discount.type == DiscountType.percentage
                                ? '${discount.value}% OFF'
                                : '\$${discount.value} OFF',
                            style: const TextStyle(
                              color: AppColors.success,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          onTap: () {
                            if (discount.code != null) {
                              _codeController.text = discount.code!;
                              _searchByCode();
                            }
                          },
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
