import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../data/models/discount_model.dart';

/// Dialog showing detailed information about a discount
class DiscountDetailsDialog extends StatelessWidget {
  final DiscountModel discount;

  const DiscountDetailsDialog({super.key, required this.discount});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: discount.isActive
                    ? AppColors.primaryGradient
                    : LinearGradient(
                        colors: [AppColors.textSecondary, AppColors.textMuted],
                      ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.local_offer,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          discount.name,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          discount.type.label,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: discount.isActive
                          ? AppColors.accentGreen.withValues(alpha: 0.3)
                          : AppColors.accentRed.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: discount.isActive
                            ? AppColors.accentGreen
                            : AppColors.accentRed,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      discount.isActive ? 'ACTIVE' : 'INACTIVE',
                      style: TextStyle(
                        color: AppColors.pureWhite,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: AppColors.pureWhite),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Description
                    _buildSection(
                      'Description',
                      Icons.description,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            discount.description,
                            style: TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Discount Details
                    _buildSection(
                      'Discount Details',
                      Icons.discount,
                      Column(
                        children: [
                          _buildDetailRow('Type', discount.type.label),
                          _buildDetailRow(
                            'Value',
                            discount.type == DiscountType.percentage
                                ? '${discount.value}%'
                                : '\$${discount.value.toStringAsFixed(2)}',
                          ),
                          _buildDetailRow('Scope', discount.scope.label),
                          if (discount.code != null)
                            _buildDetailRow(
                              'Coupon Code',
                              discount.code!,
                              isCode: true,
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Validity Period
                    _buildSection(
                      'Validity Period',
                      Icons.calendar_today,
                      Column(
                        children: [
                          _buildDetailRow(
                            'Valid From',
                            DateFormat(
                              'MMM dd, yyyy',
                            ).format(discount.validFrom),
                          ),
                          _buildDetailRow(
                            'Valid To',
                            DateFormat('MMM dd, yyyy').format(discount.validTo),
                          ),
                          if (discount.daysOfWeek != null &&
                              discount.daysOfWeek!.isNotEmpty)
                            _buildDetailRow(
                              'Days',
                              _formatDaysOfWeek(discount.daysOfWeek!),
                            ),
                          if (discount.hoursOfDay != null)
                            _buildDetailRow(
                              'Hours',
                              '${discount.hoursOfDay!['start']}:00 - ${discount.hoursOfDay!['end']}:00',
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Rules & Limits
                    _buildSection(
                      'Rules & Limits',
                      Icons.rule,
                      Column(
                        children: [
                          if (discount.minPurchaseAmount != null)
                            _buildDetailRow(
                              'Min Purchase',
                              '\$${discount.minPurchaseAmount!.toStringAsFixed(2)}',
                            ),
                          if (discount.minQuantity != null)
                            _buildDetailRow(
                              'Min Quantity',
                              '${discount.minQuantity}',
                            ),
                          if (discount.maxDiscountAmount != null)
                            _buildDetailRow(
                              'Max Discount',
                              '\$${discount.maxDiscountAmount!.toStringAsFixed(2)}',
                            ),
                          if (discount.maxUsesPerCustomer != null)
                            _buildDetailRow(
                              'Max Uses Per Customer',
                              '${discount.maxUsesPerCustomer}',
                            ),
                          if (discount.maxTotalUses != null)
                            _buildDetailRow(
                              'Total Usage Limit',
                              '${discount.currentUses} / ${discount.maxTotalUses}',
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Settings
                    _buildSection(
                      'Settings',
                      Icons.settings,
                      Column(
                        children: [
                          _buildDetailRow(
                            'Auto-Apply',
                            discount.autoApply ? 'Yes' : 'No',
                          ),
                          _buildDetailRow(
                            'Stackable',
                            discount.isStackable ? 'Yes' : 'No',
                          ),
                          _buildDetailRow('Priority', '${discount.priority}'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Applicable Items
                    if (discount.scope == DiscountScope.product &&
                        discount.applicableProducts.isNotEmpty)
                      _buildSection(
                        'Applicable Products',
                        Icons.inventory_2,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: discount.applicableProducts
                                  .map(
                                    (barcode) => Chip(
                                      label: Text(
                                        barcode,
                                        style: TextStyle(fontSize: 12),
                                      ),
                                      backgroundColor: AppColors
                                          .primaryBlueLight
                                          .withValues(alpha: 0.1),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),

                    if (discount.scope == DiscountScope.category &&
                        discount.applicableCategories.isNotEmpty)
                      _buildSection(
                        'Applicable Categories',
                        Icons.category,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: discount.applicableCategories
                                  .map(
                                    (categoryId) => Chip(
                                      label: Text(
                                        categoryId,
                                        style: TextStyle(fontSize: 12),
                                      ),
                                      backgroundColor: AppColors
                                          .primaryBlueLight
                                          .withValues(alpha: 0.1),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 24),

                    // Metadata
                    _buildSection(
                      'Metadata',
                      Icons.info_outline,
                      Column(
                        children: [
                          _buildDetailRow('Created By', discount.createdBy),
                          _buildDetailRow(
                            'Created At',
                            DateFormat(
                              'MMM dd, yyyy HH:mm',
                            ).format(discount.createdAt),
                          ),
                          _buildDetailRow(
                            'Updated At',
                            DateFormat(
                              'MMM dd, yyyy HH:mm',
                            ).format(discount.updatedAt),
                          ),
                          if (discount.lastUsedAt != null)
                            _buildDetailRow(
                              'Last Used',
                              DateFormat(
                                'MMM dd, yyyy HH:mm',
                              ).format(discount.lastUsedAt!),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, Widget content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: AppColors.primaryBlue),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.gray50,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.gray200),
          ),
          child: content,
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isCode = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.gray600,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (isCode)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primaryBlueLight.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: AppColors.primaryBlueLight.withValues(alpha: 0.3),
                ),
              ),
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryBlue,
                  fontFamily: 'monospace',
                ),
              ),
            )
          else
            Flexible(
              child: Text(
                value,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                textAlign: TextAlign.right,
              ),
            ),
        ],
      ),
    );
  }

  String _formatDaysOfWeek(List<int> days) {
    const dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    return days.map((d) => dayNames[d]).join(', ');
  }
}
