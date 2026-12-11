import 'package:flutter/material.dart';

import '../../../../core/theme/text_styles.dart';
import '../../data/models/invoice_model.dart';

/// Small warning icon shown on invoice cards when sync detected a stock
/// conflict on that invoice.
class StockConflictBadge extends StatelessWidget {
  final InvoiceModel invoice;
  final double size;

  const StockConflictBadge({
    super.key,
    required this.invoice,
    this.size = 22,
  });

  @override
  Widget build(BuildContext context) {
    if (!invoice.hasStockConflict) return const SizedBox.shrink();

    return Tooltip(
      message: stockConflictTooltip(invoice),
      child: Icon(
        Icons.warning_amber_rounded,
        color: Colors.orange.shade700,
        size: size,
      ),
    );
  }
}

/// Prominent warning banner for the invoice detail panel.
class StockConflictBanner extends StatelessWidget {
  final InvoiceModel invoice;

  const StockConflictBanner({super.key, required this.invoice});

  @override
  Widget build(BuildContext context) {
    if (!invoice.hasStockConflict) return const SizedBox.shrink();

    final skipped =
        invoice.stockConflict == 'skipped_all_items_out_of_stock';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.shade300),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            color: Colors.orange.shade800,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              skipped
                  ? 'Stock conflict: none of the items were available in cloud '
                      'stock, so this sale was NOT synced. Review manually.'
                  : 'Stock conflict: quantities on this invoice were reduced '
                      'to match available stock during sync. '
                      'Verify with the customer before fulfilling.',
              style: AppStyles.caption.copyWith(
                color: Colors.orange.shade900,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String stockConflictTooltip(InvoiceModel invoice) {
  if (invoice.stockConflict == 'skipped_all_items_out_of_stock') {
    return 'Stock conflict: sale not synced - all items out of stock';
  }
  return 'Stock conflict: quantities adjusted during sync';
}
