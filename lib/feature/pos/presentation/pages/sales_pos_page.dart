import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../data/models/tab_data.dart';
import '../cubits/pos_cubit.dart';
import '../cubits/pos_state.dart';
import '../widgets/product_grid_loader.dart';
import '../widgets/search_input.dart';
import '../widgets/cart_panel.dart';
import '../widgets/barcode_scanner_dialog.dart';

class SalesPOSPage extends StatefulWidget {
  const SalesPOSPage({super.key});

  @override
  State<SalesPOSPage> createState() => _SalesPOSPageState();
}

class _SalesPOSPageState extends State<SalesPOSPage> {
  final FocusNode _scannerFocusNode = FocusNode();
  final StringBuffer _barcodeBuffer = StringBuffer();
  DateTime _lastKeyPressTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    debugPrint('🔵 SalesPOSPage: Initializing...');
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        debugPrint('📱 SalesPOSPage: Loading products...');
        await context.read<PosCubit>().initializeProducts();
        debugPrint('✅ SalesPOSPage: Products loaded');
      } catch (e) {
        debugPrint('❌ SalesPOSPage: Error loading products: $e');
      }
    });
  }

  @override
  void dispose() {
    _scannerFocusNode.dispose();
    super.dispose();
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return;

    final now = DateTime.now();
    final difference = now.difference(_lastKeyPressTime).inMilliseconds;
    _lastKeyPressTime = now;

    // Fast keystroke detection (< 150ms between keys is typical for hardware barcode guns)
    if (difference > 150) {
      _barcodeBuffer.clear();
    }

    if (event.logicalKey == LogicalKeyboardKey.enter) {
      final code = _barcodeBuffer.toString().trim();
      _barcodeBuffer.clear();
      if (code.length >= 3) {
        final activeTab = context.read<PosCubit>().state.activeTabIndex;
        context.read<PosCubit>().scanBarcode(activeTab, code, context);
      }
    } else if (event.character != null && event.character!.isNotEmpty) {
      _barcodeBuffer.write(event.character);
    }
  }

  @override
  Widget build(BuildContext context) {
    final spacing = ResponsiveHelper.getResponsiveSpacing(context, 16);

    return BlocBuilder<PosCubit, PosState>(
      builder: (context, state) {
        final tab = state.tabs[state.activeTabIndex];
        final isMobile = ResponsiveHelper.isMobile(context);
        final isTablet = ResponsiveHelper.isTablet(context);
        final isDesktop = !isMobile && !isTablet;

        return KeyboardListener(
          focusNode: _scannerFocusNode,
          autofocus: true,
          onKeyEvent: _handleKeyEvent,
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: Column(
            children: [
              // Tabs
              Padding(
                padding: EdgeInsets.symmetric(horizontal: spacing),
                child: Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: List.generate(state.tabs.length, (index) {
                            final isActive = index == state.activeTabIndex;
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: GestureDetector(
                                onTap: () =>
                                    context.read<PosCubit>().switchTab(index),
                                child: Chip(
                                  label: Text("POS ${index + 1}"),
                                  backgroundColor: isActive
                                      ? AppColors.primaryBlue
                                      : AppColors.surface,
                                  side: BorderSide(
                                    color: isActive
                                        ? Colors.white
                                        : AppColors.border,
                                  ),
                                  labelStyle: TextStyle(
                                    color: isActive
                                        ? Colors.white
                                        : AppColors.textPrimary,
                                  ),
                                  deleteIcon:
                                      index != 0 && state.tabs.length > 1
                                      ? const Icon(
                                          Icons.close,
                                          color: AppColors.accentRed,
                                          size: 18,
                                        )
                                      : null,
                                  onDeleted: index != 0 && state.tabs.length > 1
                                      ? () => context
                                            .read<PosCubit>()
                                            .removeTab(index)
                                      : null,
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => context.read<PosCubit>().addNewTab(),
                      icon: Icon(
                        Icons.add_circle,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Main Content
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(spacing),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left: Products & Search
                      Expanded(
                        flex: 3,
                        child: Column(
                          children: [
                            SearchInput(
                              controller: tab.searchController,
                              onChanged: (value) {
                                context.read<PosCubit>().updateSearchQuery(
                                  state.activeTabIndex,
                                  value,
                                );
                              },
                              onSubmitted: (value) {
                                if (value.trim().isNotEmpty) {
                                  final added = context.read<PosCubit>().scanBarcode(
                                    state.activeTabIndex,
                                    value,
                                    context,
                                  );
                                  if (added) {
                                    tab.searchController.clear();
                                    context.read<PosCubit>().updateSearchQuery(
                                      state.activeTabIndex,
                                      '',
                                    );
                                  }
                                }
                              },
                              onScanPressed: () {
                                BarcodeScannerDialog.show(
                                  context,
                                  state.activeTabIndex,
                                );
                              },
                            ),
                            SizedBox(height: spacing),
                            Expanded(
                              child: ProductGridLoader(
                                searchQuery: tab.searchQuery,
                                onAddToCart: (product) =>
                                    context.read<PosCubit>().addToCart(
                                      state.activeTabIndex,
                                      product,
                                      context,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Right: CartPanel or Button
                      if (isDesktop) ...[
                        SizedBox(width: spacing),
                        Expanded(
                          flex: 2,
                          child: CartPanel(
                            cartItems: tab.cartItems,
                            onRemove: (barcode) => context
                                .read<PosCubit>()
                                .removeFromCart(state.activeTabIndex, barcode),
                            onIncrease: (barcode) =>
                                context.read<PosCubit>().increaseQuantity(
                                  state.activeTabIndex,
                                  barcode,
                                  context,
                                ),
                            onDecrease: (barcode) =>
                                context.read<PosCubit>().decreaseQuantity(
                                  state.activeTabIndex,
                                  barcode,
                                ),
                          ),
                        ),
                      ] else ...[
                        const SizedBox(width: 15),
                        Expanded(
                          child: FittedBox(
                            child: ElevatedButton.icon(
                              onPressed: () {
                                _showCartBottomSheet(
                                  context,
                                  tab,
                                  state.activeTabIndex,
                                );
                              },
                              icon: FittedBox(
                                child: const Icon(Icons.shopping_cart),
                              ),
                              label: FittedBox(child: const Text("Open Cart")),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 6,
                                ),
                                backgroundColor: AppColors.primaryBlue,
                                foregroundColor: AppColors.pureWhite,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
  }

  void _showCartBottomSheet(BuildContext context, TabData tab, int tabIndex) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: FractionallySizedBox(
            widthFactor: 0.9,
            heightFactor: 0.85,
            child: Center(
              child: CartPanel(
                cartItems: tab.cartItems,
                onRemove: (barcode) =>
                    context.read<PosCubit>().removeFromCart(tabIndex, barcode),
                onIncrease: (barcode) => context
                    .read<PosCubit>()
                    .increaseQuantity(tabIndex, barcode, context),
                onDecrease: (barcode) => context
                    .read<PosCubit>()
                    .decreaseQuantity(tabIndex, barcode),
              ),
            ),
          ),
        );
      },
    );
  }
}
