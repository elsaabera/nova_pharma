import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_pos/core/widgets/logo_widget.dart';
import 'package:nova_pos/core/animations/animations.dart';
import 'package:nova_pos/core/constants/colors.dart';
import 'package:nova_pos/core/responsive/responsive_layout.dart';
import 'package:nova_pos/core/theme/text_styles.dart';
import '../../../inventory/presentation/cubits/prescription_cubit.dart';
import '../pages/customer_prescriptions_page.dart';

class CustomerSidebar extends StatelessWidget {
  final bool isCollapsed;
  final VoidCallback onLogout;
  final String activeSection;
  final Function(String)? onNavigate;

  const CustomerSidebar({
    super.key,
    required this.isCollapsed,
    required this.onLogout,
    this.activeSection = 'shop',
    this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final sidebarPadding = isMobile ? 16.0 : 20.0;
    final logoSize = ResponsiveHelper.getResponsiveLogoSize(context);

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
          // Header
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
                  builder: (context, value, child) => Transform.scale(
                    scale: value,
                    child: LogoWidget(size: logoSize * 0.3),
                  ),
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
                            'PharmaPOS',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryBlue,
                            ),
                          ),
                          Text(
                            'Customer Portal',
                            style: AppStyles.caption.copyWith(
                              color: AppColors.textSecondary,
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

          // Nav Items
          Padding(
            padding: EdgeInsets.symmetric(
              vertical: sidebarPadding,
              horizontal: isCollapsed ? 8 : sidebarPadding,
            ),
            child: Column(
              children: [
                _buildNavItem(
                  context,
                  icon: Icons.shopping_bag,
                  label: 'Shop',
                  section: 'shop',
                  onTap: () => onNavigate?.call('shop'),
                ),
                const SizedBox(height: 4),
                _buildNavItemWithBadge(
                  context,
                  icon: Icons.receipt_long,
                  label: 'My Prescriptions',
                  section: 'prescriptions',
                  onTap: () {
                    if (onNavigate != null) {
                      onNavigate!('prescriptions');
                    } else {
                      _navigateToPrescriptions(context);
                    }
                  },
                ),
              ],
            ),
          ),

          const Spacer(),

          // Logout
          TweenAnimationBuilder<double>(
            duration: AnimationConstants.slow,
            tween: Tween(begin: 0.0, end: 1.0),
            builder: (context, value, child) => Transform.translate(
              offset: Offset(0, 20 * (1 - value)),
              child: Opacity(
                opacity: value,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: _buildLogoutButton(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String section,
    required VoidCallback onTap,
  }) {
    final isActive = activeSection == section;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: AnimationConstants.fast,
          padding: EdgeInsets.symmetric(
            horizontal: isCollapsed ? 0 : 16,
            vertical: 12,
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
              Icon(
                icon,
                size: 20,
                color: isActive ? AppColors.pureWhite : AppColors.primaryBlue,
              ),
              if (!isCollapsed) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isActive
                          ? AppColors.pureWhite
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItemWithBadge(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String section,
    required VoidCallback onTap,
  }) {
    final isActive = activeSection == section;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: AnimationConstants.fast,
          padding: EdgeInsets.symmetric(
            horizontal: isCollapsed ? 0 : 16,
            vertical: 12,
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
              Icon(
                icon,
                size: 20,
                color: isActive ? AppColors.pureWhite : AppColors.primaryBlue,
              ),
              if (!isCollapsed) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: isActive
                          ? AppColors.pureWhite
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
                // Pending badge from cubit
                BlocBuilder<PrescriptionCubit, PrescriptionState>(
                  builder: (context, state) {
                    if (state.pendingCount == 0) return const SizedBox.shrink();
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warning,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${state.pendingCount}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToPrescriptions(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<PrescriptionCubit>(),
          child: const CustomerPrescriptionsPage(),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final horizontalPadding = isCollapsed
        ? 12.0
        : isMobile
        ? 16.0
        : 20.0;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onLogout,
        hoverColor: AppColors.logoutHover,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: AnimationConstants.medium,
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 16,
          ),
          child: Row(
            children: [
              const Icon(Icons.logout, size: 20, color: AppColors.logout),
              if (!isCollapsed) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: AnimatedOpacity(
                    duration: AnimationConstants.fast,
                    opacity: isCollapsed ? 0.0 : 1.0,
                    child: Text(
                      'Logout',
                      style: AppStyles.bodyMedium.copyWith(
                        color: AppColors.logout,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
