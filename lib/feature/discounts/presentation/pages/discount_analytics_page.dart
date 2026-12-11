import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../widgets/discount_analytics_widget.dart';

/// Page displaying discount analytics and statistics
class DiscountAnalyticsPage extends StatelessWidget {
  const DiscountAnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.primaryBlue,
        title: const Text('Discount Analytics'),
        elevation: 0,
      ),
      body: const DiscountAnalyticsWidget(),
    );
  }
}
