// FILE: admin_inventory_page.dart

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/animations/animations.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/constants/colors.dart';
import '../../../pos/data/models/product_model.dart';
import '../../../pos/presentation/cubits/pos_cubit.dart';
import '../../../pos/presentation/cubits/pos_state.dart';
import '../../../pos/presentation/widgets/barcode_scanner_dialog.dart';
import '../widgets/add_product_dialog.dart';

class AdminInventoryPage extends StatefulWidget {
  const AdminInventoryPage({super.key});

  @override
  State<AdminInventoryPage> createState() => _AdminInventoryPageState();
}

class _AdminInventoryPageState extends State<AdminInventoryPage> {
  final FocusNode _scannerFocusNode = FocusNode();
  final StringBuffer _scannerBuffer = StringBuffer();
  DateTime _lastScannerKeyTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _scannerFocusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _scannerFocusNode.dispose();
    super.dispose();
  }

  void _handleHardwareScan(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    final now = DateTime.now();
    if (now.difference(_lastScannerKeyTime).inMilliseconds > 150) {
      _scannerBuffer.clear();
    }
    _lastScannerKeyTime = now;

    if (event.logicalKey == LogicalKeyboardKey.enter) {
      final code = _scannerBuffer.toString().trim();
      _scannerBuffer.clear();
      if (code.length >= 3) {
        _handleScannedBarcode(code);
      }
    } else if (event.character != null && event.character!.isNotEmpty) {
      _scannerBuffer.write(event.character);
    }
  }

  Future<void> _openScanToRegister() async {
    final barcode = await BarcodeScannerDialog.scan(
      context,
      title: 'Scan to Register / Update',
      subtitle: 'Scan a medicine barcode to register or update stock',
    );
    if (barcode != null && barcode.trim().isNotEmpty) {
      _handleScannedBarcode(barcode.trim());
    }
  }

  void _handleScannedBarcode(String barcode) {
    final posCubit = context.read<PosCubit>();
    final match = posCubit.state.products.cast<ProductModel?>().firstWhere(
      (p) => p != null && p.barcode.toLowerCase() == barcode.toLowerCase(),
      orElse: () => null,
    );

    if (match != null) {
      // Product exists -> Open edit dialog to adjust stock/price
      showDialog(
        context: context,
        builder: (_) => ProductDialog(
          product: match,
          onSubmit: (updatedProduct) {
            posCubit.updateProduct(updatedProduct);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("✓ '${updatedProduct.name}' updated!"),
                backgroundColor: AppColors.primaryBlue,
              ),
            );
          },
        ),
      );
    } else {
      // New product -> Open registration with pre-locked barcode
      showDialog(
        context: context,
        builder: (_) => ProductDialog(
          initialBarcode: barcode,
          onSubmit: (newProduct) {
            posCubit.addProduct(newProduct);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("✓ '${newProduct.name}' registered successfully!"),
                backgroundColor: AppColors.accentGreen,
              ),
            );
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final spacing = ResponsiveHelper.getResponsiveSpacing(context, 16.0);
    final padding = ResponsiveHelper.getResponsivePadding(context);
    final fontSize = ResponsiveHelper.getResponsiveFontSize(context, 16);
    final labelSize = ResponsiveHelper.getResponsiveFontSize(context, 14);
    final priceSize = ResponsiveHelper.getResponsiveFontSize(context, 16);
    final cardRadius = BorderRadius.circular(12);

    final crossAxisCount = ResponsiveHelper.getGridColumns(context);
    final aspectRatio = ResponsiveHelper.getCardAspectRatio(context);
    final isMobile = ResponsiveHelper.isMobile(context);

    return KeyboardListener(
      focusNode: _scannerFocusNode,
      autofocus: true,
      onKeyEvent: _handleHardwareScan,
      child: Scaffold(
        backgroundColor: AppColors.background,
        floatingActionButton: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FloatingActionButton.extended(
              heroTag: 'scan_register_fab',
              elevation: 3,
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text(
                'Scan to Register',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              onPressed: _openScanToRegister,
            ),
            const SizedBox(width: 12),
            FloatingActionButton(
              heroTag: 'manual_add_fab',
              elevation: 3,
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: Colors.white,
              tooltip: 'Add Manually',
              onPressed: () => showDialog(
                context: context,
                builder: (_) => ProductDialog(
                  onSubmit: (newProduct) {
                    context.read<PosCubit>().addProduct(newProduct);
                  },
                ),
              ),
              child: const Icon(Icons.add),
            ),
          ],
        ),
        body: TweenAnimationBuilder<double>(
          duration: AnimationConstants.slow,
          tween: Tween(begin: 0.0, end: 1.0),
          builder: (context, value, child) {
            return Transform.translate(
              offset: Offset(0, 50 * (1 - value)),
              child: Opacity(
                opacity: value,
                child: Container(
                  margin: padding,
                  decoration: AppStyles.cardDecoration,
                  padding: EdgeInsets.all(isMobile ? 32 : 8),
                  child: Padding(
                    padding: padding,
                    child: BlocBuilder<PosCubit, PosState>(
                      builder: (context, state) {
                        final products = state.products;
                        if (state.loadingProducts) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        if (products.isEmpty) {
                          return const Center(
                            child: Text('No products available'),
                          );
                        }

                        return GridView.builder(
                          itemCount: products.length,
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            childAspectRatio: aspectRatio,
                            crossAxisSpacing: spacing,
                            mainAxisSpacing: spacing,
                          ),
                          itemBuilder: (context, index) {
                            final product = products[index];
                            return Material(
                              elevation: 3,
                              borderRadius: cardRadius,
                              child: Container(
                                padding: EdgeInsets.all(spacing),
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: cardRadius,
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          Expanded(
                                            flex: 4,
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(
                                                16,
                                              ),
                                              child: FittedBox(
                                                fit: BoxFit.cover,
                                                child: CachedNetworkImage(
                                                  imageUrl:
                                                      product.imageUrl ??
                                                      'assets/images/medicine.jpg',
                                                  errorWidget: (context, url, error) {
                                                    return ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16,
                                                          ),
                                                      child: Image.asset(
                                                        'assets/images/medicine.jpg',
                                                        fit: BoxFit.cover,
                                                        width: 1200,
                                                        height: 800,
                                                      ),
                                                    );
                                                  },
                                                  fit: BoxFit.cover,
                                                  width: 1200,
                                                  height: 800,
                                                ),
                                              ),
                                            ),
                                          ),

                                          /// NAME
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              product.name,
                                              style: AppStyles.bodyLarge.copyWith(
                                                fontSize: fontSize,
                                                fontWeight: FontWeight.w600,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          SizedBox(height: spacing / 4),

                                          /// STOCK
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              'Stock: ${product.stock}',
                                              style: AppStyles.caption.copyWith(
                                                fontSize: labelSize,
                                              ),
                                            ),
                                          ),
                                          SizedBox(height: spacing / 4),

                                          /// PRICE
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              '\$${product.price.toStringAsFixed(2)}',
                                              style: AppStyles.bodyLarge.copyWith(
                                                fontSize: priceSize,
                                                color: AppColors.primaryBlue,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    /// ACTIONS
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            color: Colors.orange,
                                          ),
                                          onPressed: () => showDialog(
                                            context: context,
                                            builder: (_) => ProductDialog(
                                              product: product,
                                              onSubmit: (updatedProduct) {
                                                context.read<PosCubit>().updateProduct(updatedProduct);
                                              },
                                            ),
                                          ),
                                        ),

                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                          onPressed: () {
                                            context
                                                .read<PosCubit>()
                                                .removeProduct(product);
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
