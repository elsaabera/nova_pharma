import 'package:flutter/material.dart';
import '../../../pos/data/models/batch_model.dart';

/// Visual indicator showing batch expiry status
/// - Red badge for expired batches
/// - Orange badge for batches expiring soon (within 30 days)
/// - Green badge for good condition batches
class BatchExpiryIndicator extends StatelessWidget {
  final BatchModel batch;

  const BatchExpiryIndicator({super.key, required this.batch});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_getIcon(), size: 16, color: _getTextColor()),
          const SizedBox(width: 6),
          Text(
            _getStatusText(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _getTextColor(),
            ),
          ),
        ],
      ),
    );
  }

  Color _getBackgroundColor() {
    if (batch.isExpired) {
      return Colors.red.shade50;
    } else if (batch.isNearExpiry) {
      return Colors.orange.shade50;
    } else {
      return Colors.green.shade50;
    }
  }

  Color _getTextColor() {
    if (batch.isExpired) {
      return Colors.red.shade700;
    } else if (batch.isNearExpiry) {
      return Colors.orange.shade700;
    } else {
      return Colors.green.shade700;
    }
  }

  IconData _getIcon() {
    if (batch.isExpired) {
      return Icons.error;
    } else if (batch.isNearExpiry) {
      return Icons.warning;
    } else {
      return Icons.check_circle;
    }
  }

  String _getStatusText() {
    if (batch.isExpired) {
      return 'Expired';
    } else if (batch.isNearExpiry) {
      final days = batch.daysUntilExpiry;
      return '$days days left';
    } else {
      return 'Good';
    }
  }
}
