// ignore_for_file: use_build_context_synchronously
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nova_pos/core/config/routes/app_router.dart';
import 'package:nova_pos/core/theme/theme_cubit.dart';
import 'package:nova_pos/core/widgets/toast_helper.dart';

import '../../../../core/animations/animations.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../auth/data/helpers/firebase_helper.dart';
import 'inventory_page.dart';
import 'invoice_page.dart';
import 'sales_pos_page.dart';
import '../../../admin/presentation/pages/settings_page.dart';

import '../widgets/sidebar.dart';
import '../widgets/header.dart';
import '../widgets/dashboard_content.dart';
import '../widgets/animated_page_transition.dart';

class PharmacyDashboard extends StatefulWidget {
  const PharmacyDashboard({super.key});

  @override
  State<PharmacyDashboard> createState() => _PharmacyDashboardState();
}

class _PharmacyDashboardState extends State<PharmacyDashboard>
    with TickerProviderStateMixin {
  String _activeNavItem = 'dashboard';
  bool _isSidebarCollapsed = false;
  bool _showMobileSidebar = false;
  late AnimationController _sidebarAnimationController;
  late Animation<Offset> _sidebarSlideAnimation;

  @override
  void initState() {
    super.initState();
    _sidebarAnimationController = AnimationController(
      duration: AnimationConstants.medium,
      vsync: this,
    );

    _sidebarSlideAnimation = Tween<Offset>(begin: const Offset(-1.0, 0.0), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _sidebarAnimationController,
        curve: AnimationConstants.easeOut,
      ),
    );
  }

  @override
  void dispose() {
    _sidebarAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, themeMode) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              // Main content
              Container(
                decoration: AppStyles.backgroundGradient,
                child: Row(
                  children: [
                    // Desktop sidebar
                    if (!_isMobile || ResponsiveHelper.isTablet(context))
                      AnimatedContainer(
                        duration: AnimationConstants.medium,
                        curve: AnimationConstants.easeOut,
                        width: ResponsiveHelper.getSidebarWidth(
                          context,
                          _isSidebarCollapsed,
                        ),
                        child: Sidebar(
                          isCollapsed: _isSidebarCollapsed,
                          activeNavItem: _activeNavItem,
                          onNavigate: _setActiveNavItem,
                          onLogout: _handleLogout,
                        ),
                      ),

                    // Main content area
                    Expanded(
                      child: Column(
                        children: [
                          // Header
                          Header(
                            email:
                                FirebaseHelper.getCurrentUser()?.email ??
                                "user@pharmpos.com",
                            activeNavItem: _activeNavItem,
                            onToggleSidebar: _toggleSidebar,
                            isMobile: _isMobile,
                          ),

                          // Content area with page transitions
                          Expanded(
                            child: AnimatedPageTransition(
                              pageKey: '$_activeNavItem-$themeMode',
                              child: _getActivePage(),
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
                      color: AppColors.overlay,
                    ),
                  ),

                // Sliding sidebar
                SlideTransition(
                  position: _sidebarSlideAnimation,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: ResponsiveHelper.getSidebarWidth(context, false),
                      child: Sidebar(
                        isCollapsed: false,
                        activeNavItem: _activeNavItem,
                        onNavigate: (navItem) {
                          _setActiveNavItem(navItem);
                          _toggleSidebar();
                        },
                        onLogout: _handleLogout,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _setActiveNavItem(String navItem) {
    setState(() {
      _activeNavItem = navItem;
    });
  }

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

  void _handleLogout() async {
    try {
      await FirebaseHelper.signOut();
      if (mounted) {
        motionSnackBarSuccess(context, "Logged out successfully");
        context.go(AppRouter.kLogin);
      }
    } catch (e) {
      if (mounted) {
        motionSnackBarError(context, "Logout failed: $e");
      }
    }
  }

  Widget _buildPlaceholderContent() {
    final padding = ResponsiveHelper.getScreenPadding(context);
    final isMobile = ResponsiveHelper.isMobile(context);

    return TweenAnimationBuilder<double>(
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
              padding: EdgeInsets.all(isMobile ? 32 : 48),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedContainer(
                      duration: AnimationConstants.medium,
                      child: Icon(
                        _getModuleIcon(_activeNavItem),
                        size: isMobile ? 48 : 64,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                    SizedBox(height: isMobile ? 16 : 24),
                    Text(
                      "${_getPageTitle(_activeNavItem)} Module",
                      style: ResponsiveHelper.getResponsiveTextStyle(
                        context,
                        AppStyles.heading1,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: isMobile ? 12 : 16),
                    Text(
                      "This section is ready for your $_activeNavItem functionality implementation.",
                      style: ResponsiveHelper.getResponsiveTextStyle(
                        context,
                        AppStyles.bodyLarge,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _getActivePage() {
    switch (_activeNavItem) {
      case 'dashboard':
        return DashboardContent(onNavigate: _setActiveNavItem);
      case 'sales':
        return const SalesPOSPage();
      case 'inventory':
        return const InventoryPage();
      case 'settings':
        return const SettingsPage();
      case 'invoices':
        return const InvoicePage();
      default:
        return _buildPlaceholderContent();
    }
  }

  IconData _getModuleIcon(String navItem) {
    switch (navItem) {
      case 'sales':
        return Icons.point_of_sale;
      case 'inventory':
        return Icons.inventory_2;
      case 'settings':
        return Icons.settings;
      case 'invoices':
        return Icons.receipt_long;

      default:
        return Icons.dashboard;
    }
  }

  bool get _isMobile => ResponsiveHelper.isMobile(context);

  String _getPageTitle(String navItem) {
    switch (navItem) {
      case 'sales':
        return 'Sales POS';

      default:
        return navItem.isEmpty
            ? ''
            : navItem[0].toUpperCase() + navItem.substring(1);
    }
  }
}
