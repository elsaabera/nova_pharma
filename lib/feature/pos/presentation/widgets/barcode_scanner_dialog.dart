import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../cubits/pos_cubit.dart';
import '../cubits/pos_state.dart';

class BarcodeScannerDialog extends StatefulWidget {
  final int? activeTabIndex;
  final ValueChanged<String>? onBarcodeScanned;
  final String title;
  final String subtitle;
  final bool popOnScan;

  const BarcodeScannerDialog({
    super.key,
    this.activeTabIndex,
    this.onBarcodeScanned,
    this.title = 'Barcode Scanner',
    this.subtitle = 'Scan with USB scanner gun or enter barcode manually',
    this.popOnScan = false,
  });

  static Future<void> show(BuildContext context, int activeTabIndex) {
    return showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => BlocProvider.value(
        value: context.read<PosCubit>(),
        child: BarcodeScannerDialog(activeTabIndex: activeTabIndex),
      ),
    );
  }

  static Future<String?> scan(
    BuildContext context, {
    String title = 'Scan Barcode',
    String subtitle = 'Scan product barcode or enter manually',
  }) {
    return showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => BlocProvider.value(
        value: context.read<PosCubit>(),
        child: BarcodeScannerDialog(
          title: title,
          subtitle: subtitle,
          popOnScan: true,
        ),
      ),
    );
  }

  @override
  State<BarcodeScannerDialog> createState() => _BarcodeScannerDialogState();
}

class _BarcodeScannerDialogState extends State<BarcodeScannerDialog>
    with SingleTickerProviderStateMixin {
  final TextEditingController _barcodeController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  late AnimationController _laserController;
  late Animation<double> _laserAnimation;
  String? _lastScanned;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _laserAnimation = Tween<double>(begin: 0.05, end: 0.95).animate(
      CurvedAnimation(parent: _laserController, curve: Curves.easeInOut),
    );

    // Auto-focus input for USB barcode gun
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    _focusNode.dispose();
    _laserController.dispose();
    super.dispose();
  }

  void _handleBarcodeSubmit(String rawBarcode) {
    final barcode = rawBarcode.trim();
    if (barcode.isEmpty) return;

    if (widget.popOnScan) {
      if (widget.onBarcodeScanned != null) {
        widget.onBarcodeScanned!(barcode);
      }
      Navigator.of(context).pop(barcode);
      return;
    }

    if (widget.onBarcodeScanned != null) {
      widget.onBarcodeScanned!(barcode);
    }

    bool success = false;
    if (widget.activeTabIndex != null) {
      success = context.read<PosCubit>().scanBarcode(
        widget.activeTabIndex!,
        barcode,
        context,
      );
    }

    setState(() {
      _lastScanned = barcode;
      _isSuccess = success;
    });

    _barcodeController.clear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PosCubit, PosState>(
      builder: (context, state) {
        return Dialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: AppColors.border),
          ),
          child: Container(
            width: 480,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primaryBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.qr_code_scanner,
                        color: AppColors.primaryBlue,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: AppStyles.heading3.copyWith(
                              color: AppColors.textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            widget.subtitle,
                            style: AppStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, color: AppColors.textSecondary),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Animated Scanner Viewfinder
                Container(
                  height: 150,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.isDarkMode
                        ? const Color(0xFF0F172A)
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _isSuccess
                          ? AppColors.accentGreen
                          : AppColors.primaryBlue.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Barcode icon in background
                      Opacity(
                        opacity: 0.12,
                        child: Icon(
                          Icons.qr_code_2,
                          size: 110,
                          color: AppColors.textPrimary,
                        ),
                      ),

                      // Animated Laser Beam
                      AnimatedBuilder(
                        animation: _laserAnimation,
                        builder: (context, child) {
                          return Align(
                            alignment: Alignment(0.0, (_laserAnimation.value * 2) - 1.0),
                            child: Container(
                              height: 2.5,
                              margin: const EdgeInsets.symmetric(horizontal: 24),
                              decoration: BoxDecoration(
                                color: AppColors.accentRed,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.accentRed.withValues(alpha: 0.8),
                                    blurRadius: 8,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      // Corner markers
                      Positioned(
                        top: 12,
                        left: 12,
                        child: _buildCorner(top: true, left: true),
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: _buildCorner(top: true, left: false),
                      ),
                      Positioned(
                        bottom: 12,
                        left: 12,
                        child: _buildCorner(top: false, left: true),
                      ),
                      Positioned(
                        bottom: 12,
                        right: 12,
                        child: _buildCorner(top: false, left: false),
                      ),

                      // Status Overlay
                      if (_lastScanned != null)
                        Positioned(
                          bottom: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: (_isSuccess
                                      ? AppColors.accentGreen
                                      : AppColors.accentRed)
                                  .withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _isSuccess
                                  ? '✓ Added: $_lastScanned'
                                  : '✗ Not found: $_lastScanned',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Manual Input Field / Scanner Entry
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _barcodeController,
                        focusNode: _focusNode,
                        autofocus: true,
                        style: AppStyles.bodyLarge.copyWith(
                          color: AppColors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Ready for scan or type barcode...',
                          hintStyle: AppStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          prefixIcon: Icon(
                            Icons.keyboard,
                            color: AppColors.primaryBlue,
                            size: 20,
                          ),
                          filled: true,
                          fillColor: AppColors.isDarkMode
                              ? const Color(0xFF1E293B)
                              : const Color(0xFFF8FAFC),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: AppColors.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: AppColors.primaryBlue,
                              width: 2,
                            ),
                          ),
                        ),
                        onSubmitted: _handleBarcodeSubmit,
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () =>
                          _handleBarcodeSubmit(_barcodeController.text),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(widget.popOnScan ? 'Use Barcode' : 'Add'),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Quick test barcodes section
                if (state.products.isNotEmpty) ...[
                  Row(
                    children: [
                      Icon(
                        Icons.touch_app,
                        size: 15,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Quick Test (Click to simulate scan):',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    constraints: const BoxConstraints(maxHeight: 110),
                    child: SingleChildScrollView(
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: state.products.take(8).map((p) {
                          return ActionChip(
                            avatar: Icon(
                              Icons.medication,
                              size: 14,
                              color: AppColors.primaryBlue,
                            ),
                            label: Text(
                              '${p.name} (${p.barcode})',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            backgroundColor: AppColors.isDarkMode
                                ? const Color(0xFF1E293B)
                                : const Color(0xFFF1F5F9),
                            side: BorderSide(color: AppColors.border),
                            onPressed: () => _handleBarcodeSubmit(p.barcode),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCorner({required bool top, required bool left}) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        border: Border(
          top: top
              ? BorderSide(color: AppColors.primaryBlue, width: 3)
              : BorderSide.none,
          bottom: !top
              ? BorderSide(color: AppColors.primaryBlue, width: 3)
              : BorderSide.none,
          left: left
              ? BorderSide(color: AppColors.primaryBlue, width: 3)
              : BorderSide.none,
          right: !left
              ? BorderSide(color: AppColors.primaryBlue, width: 3)
              : BorderSide.none,
        ),
      ),
    );
  }
}
