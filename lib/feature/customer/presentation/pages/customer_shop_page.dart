import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_pos/core/constants/colors.dart';
import 'package:nova_pos/core/responsive/responsive_layout.dart';
import 'package:nova_pos/core/widgets/toast_helper.dart';
import 'package:nova_pos/core/animations/animations.dart';
import 'package:nova_pos/core/theme/text_styles.dart';
import 'package:nova_pos/core/theme/theme_cubit.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import 'package:nova_pos/core/config/routes/app_router.dart';
import 'package:nova_pos/feature/auth/data/helpers/firebase_helper.dart';
import '../cubits/customer_shop_cubit.dart';
import '../cubits/customer_shop_state.dart';
import '../widgets/product_card_customer.dart';
import '../widgets/checkout_dialog.dart';
import '../widgets/customer_sidebar.dart';
import '../../../inventory/presentation/cubits/prescription_cubit.dart';
import 'customer_prescriptions_page.dart';

class CustomerShopPage extends StatefulWidget {
  const CustomerShopPage({super.key});

  @override
  State<CustomerShopPage> createState() => _CustomerShopPageState();
}

class _CustomerShopPageState extends State<CustomerShopPage>
    with TickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  bool _isSidebarCollapsed = false;
  bool _showMobileSidebar = false;
  String _activeSection = 'shop';
  late AnimationController _sidebarAnimationController;
  late Animation<double> _sidebarSlideAnimation;
  bool _showUserMenu = false;
  OverlayEntry? _overlayEntry;
  late AnimationController _menuAnimationController;
  late Animation<double> _menuScaleAnimation;
  late Animation<double> _menuOpacityAnimation;
  final LayerLink _layerLink = LayerLink();

  @override
  void initState() {
    super.initState();
    debugPrint('🔵 CustomerShopPage: Initializing...');

    _sidebarAnimationController = AnimationController(
      duration: AnimationConstants.medium,
      vsync: this,
    );

    _sidebarSlideAnimation = Tween<double>(begin: -1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _sidebarAnimationController,
        curve: AnimationConstants.easeOut,
      ),
    );

    _menuAnimationController = AnimationController(
      duration: AnimationConstants.fast,
      vsync: this,
    );

    _menuScaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _menuAnimationController,
        curve: AnimationConstants.easeOut,
      ),
    );

    _menuOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _menuAnimationController,
        curve: AnimationConstants.easeOut,
      ),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        debugPrint('📱 CustomerShopPage: Loading products...');
        await context.read<CustomerShopCubit>().loadProducts();
        debugPrint('✅ CustomerShopPage: Products loaded');
      } catch (e) {
        debugPrint('❌ CustomerShopPage: Error loading products: $e');
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _sidebarAnimationController.dispose();
    _menuAnimationController.dispose();
    _removeOverlay();
    super.dispose();
  }

  bool get _isMobile => ResponsiveHelper.isMobile(context);

  void _toggleSidebar() {
    setState(() {
      if (_isMobile) {
        _showMobileSidebar = !_showMobileSidebar;
        if (_showMobileSidebar) {
          _sidebarAnimationController.forward();
        } else {
          _sidebarAnimationController.reverse();
        }
      } else {
        _isSidebarCollapsed = !_isSidebarCollapsed;
      }
    });
  }

  void _showOverlayMenu() {
    final email = FirebaseAuth.instance.currentUser?.email ?? 'Customer';
    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: _isMobile ? 200 : 220,
        child: CompositedTransformFollower(
          link: _layerLink,
          offset: const Offset(-140, 50),
          child: Material(
            color: Colors.transparent,
            child: BlocBuilder<ThemeCubit, ThemeMode>(
              builder: (context, themeMode) {
                return FadeTransition(
                  opacity: _menuOpacityAnimation,
                  child: ScaleTransition(
                    scale: _menuScaleAnimation,
                    alignment: Alignment.topRight,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 25,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // User info section
                          Container(
                            padding: EdgeInsets.all(_isMobile ? 12 : 16),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: AppColors.border),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  email.split('@').first,
                                  style: AppStyles.bodyLarge.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  email,
                                  style: AppStyles.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Night‑mode toggle
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      themeMode == ThemeMode.dark
                                          ? Icons.nightlight_round
                                          : Icons.wb_sunny_outlined,
                                      size: 16,
                                      color: AppColors.textPrimary,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Night Mode',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                Switch.adaptive(
                                  value: themeMode == ThemeMode.dark,
                                  activeColor: AppColors.darkPrimary,
                                  onChanged: (val) {
                                    context.read<ThemeCubit>().setThemeMode(
                                      val ? ThemeMode.dark : ThemeMode.light,
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    Overlay.of(context, rootOverlay: true).insert(_overlayEntry!);
    _menuAnimationController.forward();
  }

  void _removeOverlay() {
    if (_overlayEntry?.mounted ?? false) {
      _overlayEntry?.remove();
    }
  }

  void _toggleUserMenu({bool? forceClose}) {
    final shouldShow = forceClose == true ? false : !_showUserMenu;
    setState(() {
      _showUserMenu = shouldShow;
      if (_showUserMenu) {
        _showOverlayMenu();
      } else {
        _menuAnimationController.reverse();
        _removeOverlay();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final spacing = ResponsiveHelper.getResponsiveSpacing(context, 16);

    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) {
        return BlocBuilder<CustomerShopCubit, CustomerShopState>(
          builder: (context, state) {
            final isMobile = ResponsiveHelper.isMobile(context);
            final isTablet = ResponsiveHelper.isTablet(context);
            final isDesktop = !isMobile && !isTablet;

            return Scaffold(
              backgroundColor: AppColors.background,
              body: Stack(
            children: [
              // Main content
              Container(
                decoration: AppStyles.backgroundGradient,
                child: Row(
                  children: [
                    // Desktop/Tablet sidebar
                    if (!_isMobile || ResponsiveHelper.isTablet(context))
                      AnimatedContainer(
                        duration: AnimationConstants.medium,
                        curve: AnimationConstants.easeOut,
                        width: ResponsiveHelper.getSidebarWidth(
                          context,
                          _isSidebarCollapsed,
                        ),
                        child: CustomerSidebar(
                          isCollapsed: _isSidebarCollapsed,
                          onLogout: _handleLogout,
                          activeSection: _activeSection,
                          onNavigate: _handleNavigation,
                        ),
                      ),

                    // Main content area
                    Expanded(
                      child: Column(
                        children: [
                          // Header
                          _buildHeader(context, state, spacing),

                          // Content area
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
                                        // Search Input
                                        TextField(
                                          controller: _searchController,
                                          decoration: InputDecoration(
                                            hintText:
                                                'Search by name or barcode...',
                                            prefixIcon: const Icon(
                                              Icons.search,
                                            ),
                                            suffixIcon:
                                                _searchController
                                                    .text
                                                    .isNotEmpty
                                                ? IconButton(
                                                    icon: Icon(Icons.clear),
                                                    onPressed: () {
                                                      _searchController.clear();
                                                      context
                                                          .read<
                                                            CustomerShopCubit
                                                          >()
                                                          .searchProducts('');
                                                    },
                                                  )
                                                : null,
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            filled: true,
                                            fillColor: AppColors.surface,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 16,
                                                  vertical: 12,
                                                ),
                                          ),
                                          onChanged: (value) {
                                            context
                                                .read<CustomerShopCubit>()
                                                .searchProducts(value);
                                          },
                                        ),

                                        SizedBox(height: spacing),

                                        // Product Grid
                                        Expanded(
                                          child: _buildProductGrid(
                                            context,
                                            state,
                                            spacing,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Right: Cart Panel or Button
                                  if (isDesktop) ...[
                                    SizedBox(width: spacing),
                                    Expanded(
                                      flex: 2,
                                      child: _buildCartPanel(context, state),
                                    ),
                                  ] else ...[
                                    const SizedBox(width: 15),
                                    Expanded(
                                      child: FittedBox(
                                        child: ElevatedButton.icon(
                                          onPressed: () => _showCartBottomSheet(
                                            context,
                                            state,
                                          ),
                                          icon: const FittedBox(
                                            child: Icon(Icons.shopping_cart),
                                          ),
                                          label: const FittedBox(
                                            child: Text("Open Cart"),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 20,
                                              vertical: 6,
                                            ),
                                            backgroundColor:
                                                AppColors.primaryBlue,
                                            foregroundColor: Colors.white,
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
                  ],
                ),
              ),

              // Mobile sidebar overlay and sidebar
              if (_isMobile) ...[
                // Overlay
                if (_showMobileSidebar)
                  GestureDetector(
                    onTap: _toggleSidebar,
                    child: AnimatedContainer(
                      duration: AnimationConstants.fast,
                      color: _showMobileSidebar
                          ? AppColors.overlay
                          : Colors.transparent,
                    ),
                  ),

                // Mobile sidebar
                AnimatedBuilder(
                  animation: _sidebarAnimationController,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(280 * _sidebarSlideAnimation.value, 0),
                      child: SizedBox(
                        width: 280,
                        height: double.infinity,
                        child: CustomerSidebar(
                          isCollapsed: false,
                          onLogout: _handleLogout,
                          activeSection: _activeSection,
                          onNavigate: _handleNavigation,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        );
          },
        );
      },
    );
  }

  Widget _buildHeader(
    BuildContext context,
    CustomerShopState state,
    double spacing,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: spacing, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Menu button (mobile)
          if (_isMobile)
            IconButton(icon: const Icon(Icons.menu), onPressed: _toggleSidebar),

          const SizedBox(width: 8),

          // Title
          const Text(
            'Shop Products',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const Spacer(),

          // User Profile Icon (Top Right)
          CompositedTransformTarget(
            link: _layerLink,
            child: InkWell(
              onTap: _toggleUserMenu,
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: AnimationConstants.fast,
                width: 40,
                height: 40,
                decoration: AppStyles.primaryGradient.copyWith(
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  (FirebaseAuth.instance.currentUser?.email ?? 'C')
                      .split('@')
                      .first[0]
                      .toUpperCase(),
                  style: TextStyle(
                    color: AppColors.surface,
                    fontWeight: FontWeight.w600,
                    fontSize: _isMobile ? 14 : 16,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Cart Icon with Badge (mobile/tablet)
          if (!ResponsiveHelper.isDesktop(context))
            Stack(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.shopping_cart,
                    color: AppColors.primaryBlue,
                    size: 28,
                  ),
                  onPressed: () => _showCartBottomSheet(context, state),
                ),
                if (state.cartItemCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 18,
                        minHeight: 18,
                      ),
                      child: Text(
                        '${state.cartItemCount}',
                        style: TextStyle(
                          color: AppColors.surface,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildProductGrid(
    BuildContext context,
    CustomerShopState state,
    double spacing,
  ) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final isTablet = ResponsiveHelper.isTablet(context);
    final crossAxisCount = isMobile
        ? 2
        : isTablet
        ? 2
        : 3;

    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.filteredProducts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              state.searchQuery.isEmpty
                  ? 'No products available'
                  : 'No products match your search',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              state.searchQuery.isEmpty
                  ? 'Products will appear here when available'
                  : 'Try a different search term',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      itemCount: state.filteredProducts.length,
      padding: EdgeInsets.all(spacing),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
        childAspectRatio: 0.7,
      ),
      itemBuilder: (context, index) {
        final product = state.filteredProducts[index];
        return ProductCardCustomer(
          product: product,
          onAddToCart: () {
            context.read<CustomerShopCubit>().addToCart(product);
            motionSnackBarSuccess(context, '${product.name} added to cart');
          },
        );
      },
    );
  }

  Widget _buildCartPanel(BuildContext context, CustomerShopState state) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          // Cart Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primaryBlue,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.shopping_cart, color: Colors.white),
                const SizedBox(width: 8),
                Text(
                  'Your Cart (${state.cartItemCount})',
                  style: TextStyle(
                    color: AppColors.surface,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Cart Items
          Expanded(
            child: state.cart.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Your cart is empty',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: state.cart.length,
                    itemBuilder: (context, index) {
                      final item = state.cart[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            children: [
                              // Product Image
                              Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(8),
                                  color: Colors.grey.shade200,
                                ),
                                child: item.imageUrl != null
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          item.imageUrl!,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              const Icon(Icons.image),
                                        ),
                                      )
                                    : const Icon(Icons.medication),
                              ),

                              const SizedBox(width: 12),

                              // Product Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '\$${item.price.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        color: AppColors.primaryBlue,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Quantity Controls
                              Column(
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: Icon(Icons.remove_circle_outline),
                                        iconSize: 20,
                                        color: Colors.red,
                                        onPressed: () {
                                          context
                                              .read<CustomerShopCubit>()
                                              .updateQuantity(
                                                item.barcode,
                                                item.quantity - 1,
                                              );
                                        },
                                      ),
                                      Text(
                                        '${item.quantity}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(Icons.add_circle_outline),
                                        iconSize: 20,
                                        color: Colors.green,
                                        onPressed: () {
                                          context
                                              .read<CustomerShopCubit>()
                                              .updateQuantity(
                                                item.barcode,
                                                item.quantity + 1,
                                              );
                                        },
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '\$${(item.price * item.quantity).toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // Total and Checkout
          if (state.cart.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '\$${state.cartTotal.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _showCheckoutDialog(context),
                      icon: Icon(Icons.payment),
                      label: const Text('Proceed to Checkout'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _showCartBottomSheet(BuildContext context, CustomerShopState state) {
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
            child: Center(child: _buildCartPanel(context, state)),
          ),
        );
      },
    );
  }

  void _showCheckoutDialog(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      motionSnackBarError(context, 'Please login to checkout');
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => CheckoutDialog(
        customerId: user.uid,
        customerEmail: user.email ?? '',
        customerName: user.displayName,
        total: context.read<CustomerShopCubit>().state.cartTotal,
        onPaymentSuccess: (paymentMethod, paymentId) async {
          final cubit = context.read<CustomerShopCubit>();
          try {
            // Create order
            final order = await cubit.createOrder(user.uid, user.email ?? '');

            // Complete order with payment info
            await cubit.completeOrder(order.id, paymentMethod, paymentId);

            if (context.mounted) {
              Navigator.pop(dialogContext);
              motionSnackBarSuccess(
                context,
                'Order placed successfully! Order ID: ${order.id}',
              );
            }
          } catch (e) {
            if (context.mounted) {
              motionSnackBarError(context, 'Checkout failed: $e');
            }
          }
        },
      ),
    );
  }

  void _handleLogout() async {
    debugPrint('🔴 CustomerShopPage: Logout initiated');

    // Sign out using FirebaseHelper
    await FirebaseHelper.signOut();

    // Clear role cache to prevent routing issues on next login
    AppRouter.clearRoleCache();

    // Redirect to login
    if (context.mounted) {
      context.go(AppRouter.kLogin);
      motionSnackBarSuccess(context, 'Logout successful');
    }
  }

  void _handleNavigation(String section) {
    setState(() {
      _activeSection = section;
      // Close mobile sidebar on navigation
      if (_isMobile) {
        _showMobileSidebar = false;
        _sidebarAnimationController.reverse();
      }
    });

    if (section == 'prescriptions') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: context.read<PrescriptionCubit>(),
            child: const CustomerPrescriptionsPage(),
          ),
        ),
      ).then((_) {
        // Reset to shop when coming back
        setState(() => _activeSection = 'shop');
      });
    }
  }
}
