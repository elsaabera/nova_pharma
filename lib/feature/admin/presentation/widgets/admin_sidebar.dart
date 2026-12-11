import 'package:flutter/material.dart';
import 'package:nova_pos/core/widgets/logo_widget.dart';

import '../../../../core/animations/animations.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/theme/text_styles.dart';

import '../../../pos/data/models/nav_item.dart';

class AdminSidebar extends StatelessWidget {
  final bool isCollapsed;
  final String activeNavItem;
  final Function(String) onNavigate;
  final VoidCallback onLogout;

  const AdminSidebar({
    super.key,
    required this.isCollapsed,
    required this.activeNavItem,
    required this.onNavigate,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final sidebarPadding = isMobile ? 16.0 : 20.0;
    final logoSize = ResponsiveHelper.getResponsiveLogoSize(context);

    final navItems = [
      const NavItem(
        id: "dashboard",
        label: "Dashboard",
        iconPath: "assets/images/dashboard.png",
      ),
      const NavItem(
        id: "sales",
        label: "Sales POS",
        iconPath: "assets/images/cart.png",
      ),
      const NavItem(
        id: "inventory",
        label: "Inventory",
        iconPath: "assets/images/inventory1.png",
      ),
      const NavItem(
        id: "suppliers",
        label: "Suppliers",
        iconPath: "assets/images/dashboard.png",
      ),
      const NavItem(
        id: "categories",
        label: "Categories",
        iconPath: "assets/images/dashboard.png",
      ),
      const NavItem(
        id: "batches",
        label: "Batches",
        iconPath: "assets/images/dashboard.png",
      ),
      const NavItem(
        id: "invoices",
        label: "Invoices",
        iconPath: "assets/images/bill.png",
      ),
      const NavItem(
        id: "returns",
        label: "Returns & Refunds",
        iconPath: "assets/images/dashboard.png",
      ),
      const NavItem(
        id: "discounts",
        label: "Discounts",
        iconPath: "assets/images/dashboard.png",
      ),
      const NavItem(
        id: "branches",
        label: "Branches",
        iconPath: "assets/images/dashboard.png",
      ),
      const NavItem(
        id: "prescriptions",
        label: "Prescriptions",
        iconPath: "assets/images/dashboard.png",
      ),
      const NavItem(
        id: "commissions",
        label: "Commissions",
        iconPath: "assets/images/dashboard.png",
      ),
      const NavItem(
        id: "analytics",
        label: "Analytics",
        iconPath: "assets/images/dashboard.png",
      ),
      const NavItem(
        id: "audit",
        label: "Audit Trail",
        iconPath: "assets/images/dashboard.png",
      ),
      const NavItem(
        id: "users",
        label: "User Management",
        iconPath:
            "assets/images/dashboard.png", // You can add a custom users icon
      ),
      const NavItem(
        id: "settings",
        label: "Settings",
        iconPath:
            "assets/images/dashboard.png", // You can add a custom settings icon
      ),
    ];

    return AnimatedContainer(
      duration: AnimationConstants.medium,
      curve: AnimationConstants.easeOut,
      width: ResponsiveHelper.getSidebarWidth(context, isCollapsed),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.border)),
        boxShadow: [AppStyles.cardShadow],
      ),
      child: Column(
        children: [
          // Header with Animation
          AnimatedContainer(
            duration: AnimationConstants.medium,
            padding: EdgeInsets.all(sidebarPadding),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                TweenAnimationBuilder<double>(
                  duration: AnimationConstants.medium,
                  tween: Tween(begin: 0.0, end: 1.0),
                  builder: (context, value, child) {
                    return Transform.scale(
                      scale: value,
                      child: LogoWidget(size: logoSize * 0.3),
                    );
                  },
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: AnimatedOpacity(
                      duration: AnimationConstants.fast,
                      opacity: isCollapsed ? 0.0 : 1.0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "PharmaPOS",
                            style: ResponsiveHelper.getResponsiveTextStyle(
                              context,
                              AppStyles.heading2,
                            ),
                          ),
                          Text(
                            "Admin Panel",
                            style: ResponsiveHelper.getResponsiveTextStyle(
                              context,
                              AppStyles.caption.copyWith(
                                color: Colors.purple,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Navigation Items with Staggered Animation
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: sidebarPadding),
              child: ListView(
                children: navItems
                    .map((item) => _buildNavItem(context, item))
                    .toList(),
              ),
            ),
          ),

          // Logout Button with Animation
          TweenAnimationBuilder<double>(
            duration: AnimationConstants.slow,
            tween: Tween(begin: 0.0, end: 1.0),
            builder: (context, value, child) {
              return Transform.translate(
                offset: Offset(0, 20 * (1 - value)),
                child: Opacity(
                  opacity: value,
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: sidebarPadding),
                    decoration: BoxDecoration(
                      border: Border(top: BorderSide(color: AppColors.border)),
                    ),
                    child: _buildLogoutButton(context),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, NavItem item) {
    final isActive = activeNavItem == item.id;
    final isMobile = ResponsiveHelper.isMobile(context);
    final horizontalPadding = isCollapsed
        ? (isMobile ? 16.0 : 20.0)
        : (isMobile ? 20.0 : 24.0);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => onNavigate(item.id),
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: AnimationConstants.fast,
            padding: EdgeInsets.symmetric(
              horizontal: isCollapsed ? 0 : 16,
              vertical: isMobile ? 14 : 16,
            ),
            decoration: isActive
                ? AppStyles.primaryGradient.copyWith(
                    borderRadius: BorderRadius.circular(10),
                  )
                : null,
            child: Row(
              mainAxisAlignment: isCollapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: AnimationConstants.fast,
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: _getIcon(item, isActive),
                  ),
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 16),
                  Expanded(
                    child: AnimatedDefaultTextStyle(
                      duration: AnimationConstants.fast,
                      style: ResponsiveHelper.getResponsiveTextStyle(
                        context,
                        AppStyles.bodyMedium.copyWith(
                          color: isActive
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                      child: Text(item.label),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _getIcon(NavItem item, bool isActive) {
    IconData iconData;
    switch (item.id) {
      case 'dashboard':
        iconData = Icons.dashboard;
        break;
      case 'sales':
        iconData = Icons.point_of_sale;
        break;
      case 'inventory':
        iconData = Icons.inventory_2;
        break;
      case 'suppliers':
        iconData = Icons.business;
        break;
      case 'categories':
        iconData = Icons.category;
        break;
      case 'batches':
        iconData = Icons.inventory;
        break;
      case 'invoices':
        iconData = Icons.receipt_long;
        break;
      case 'returns':
        iconData = Icons.assignment_return;
        break;
      case 'discounts':
        iconData = Icons.local_offer;
        break;
      case 'branches':
        iconData = Icons.store;
        break;
      case 'prescriptions':
        iconData = Icons.receipt_long;
        break;
      case 'commissions':
        iconData = Icons.payments;
        break;
      case 'analytics':
        iconData = Icons.analytics;
        break;
      case 'audit':
        iconData = Icons.history;
        break;
      case 'users':
        iconData = Icons.people;
        break;
      case 'settings':
        iconData = Icons.settings;
        break;
      default:
        iconData = Icons.dashboard;
    }

    return Icon(
      iconData,
      color: isActive ? Colors.white : AppColors.primaryBlue,
      size: 20,
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final horizontalPadding = isCollapsed
        ? (isMobile ? 16.0 : 20.0)
        : (isMobile ? 20.0 : 24.0);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onLogout,
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: AnimationConstants.fast,
            padding: EdgeInsets.symmetric(
              horizontal: isCollapsed ? 0 : 16,
              vertical: isMobile ? 14 : 16,
            ),
            child: Row(
              mainAxisAlignment: isCollapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                const AnimatedSwitcher(
                  duration: AnimationConstants.fast,
                  child: Icon(Icons.logout, size: 20, color: AppColors.logout),
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 16),
                  Expanded(
                    child: AnimatedDefaultTextStyle(
                      duration: AnimationConstants.fast,
                      style: ResponsiveHelper.getResponsiveTextStyle(
                        context,
                        AppStyles.bodyMedium.copyWith(color: AppColors.logout),
                      ),
                      child: const Text("Logout"),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
