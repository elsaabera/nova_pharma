import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:nova_pos/core/theme/theme_cubit.dart';
import 'package:nova_pos/feature/pos/presentation/widgets/connection_status_Indicator.dart';
import '../../../../core/animations/animations.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../admin/presentation/widgets/branch_selector_widget.dart';

class Header extends StatefulWidget {
  final String activeNavItem;
  final String email;
  final VoidCallback onToggleSidebar;
  final bool isMobile;

  const Header({
    super.key,
    required this.activeNavItem,
    required this.onToggleSidebar,
    required this.isMobile,
    required this.email,
  });

  @override
  State<Header> createState() => _HeaderState();
}

class _HeaderState extends State<Header> with SingleTickerProviderStateMixin {
  bool _showUserMenu = false;
  OverlayEntry? _overlayEntry;
  late AnimationController _menuAnimationController;
  late Animation<double> _menuScaleAnimation;
  late Animation<double> _menuOpacityAnimation;
  final LayerLink _layerLink = LayerLink();

  @override
  void initState() {
    super.initState();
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
  }

  @override
  void dispose() {
    _menuAnimationController.dispose();
    _removeOverlay();
    super.dispose();
  }

  void _showOverlayMenu() {
    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        width: widget.isMobile ? 200 : 230,
        child: CompositedTransformFollower(
          link: _layerLink,
          offset: const Offset(-170, 50),
          child: Material(
            color: Colors.transparent,
            child: FadeTransition(
              opacity: _menuOpacityAnimation,
              child: ScaleTransition(
                scale: _menuScaleAnimation,
                alignment: Alignment.topRight,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppColors.cardShadowHover,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: EdgeInsets.all(widget.isMobile ? 12 : 16),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: AppColors.border),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.email.split('@').first,
                              style: AppStyles.bodyLarge.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(widget.email, style: AppStyles.bodySmall),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Night Mode',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Switch.adaptive(
                              value: AppColors.isDarkMode,
                              activeColor: AppColors.darkPrimary,
                              onChanged: (val) {
                                context.read<ThemeCubit>().setThemeMode(
                                  val ? ThemeMode.dark : ThemeMode.light,
                                );
                                _removeOverlay();
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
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
      _overlayEntry = null;
    }
    _showUserMenu = false;
  }

  void _toggleUserMenu() {
    if (_showUserMenu) {
      _menuAnimationController.reverse().then((_) => _removeOverlay());
    } else {
      _showOverlayMenu();
      _showUserMenu = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final horizontalPadding = isMobile ? 16.0 : 24.0;
    final verticalPadding = isMobile ? 12.0 : 16.0;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: AppColors.isDarkMode ? 0.2 : 0.03,
            ),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      child: Row(
        children: [
          // Title & Menu
          Expanded(
            flex: 5,
            child: Row(
              children: [
                if (isMobile)
                  Container(
                    margin: const EdgeInsets.only(right: 16),
                    child: Material(
                      color: AppColors.cardBackground,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        onTap: widget.onToggleSidebar,
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 40,
                          height: 40,
                          child: Icon(
                            Icons.menu,
                            size: 20,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
                Flexible(
                  child: AnimatedSwitcher(
                    duration: AnimationConstants.medium,
                    child: Text(
                      _getPageTitle(widget.activeNavItem),
                      key: ValueKey(widget.activeNavItem),
                      style: ResponsiveHelper.getResponsiveTextStyle(
                        context,
                        AppStyles.heading1,
                      ),
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            flex: 5,
            child: Align(
              alignment: Alignment.centerRight,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Wrap(
                  spacing: isMobile ? 10 : 14,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // Connection Status
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isMobile ? 10 : 14,
                        vertical: isMobile ? 6 : 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const ConnectionStatusIndicator(),
                    ),

                    const SizedBox(width: 8),

                    // Branch Selector
                    const BranchSelectorWidget(),

                    // Light / Night Mode Toggle Button
                    BlocBuilder<ThemeCubit, ThemeMode>(
                      builder: (context, themeMode) {
                        final isDark =
                            themeMode == ThemeMode.dark ||
                            (themeMode == ThemeMode.system &&
                                Theme.of(context).brightness ==
                                    Brightness.dark);
                        return Tooltip(
                          message: isDark
                              ? 'Switch to Light Mode'
                              : 'Switch to Night Mode',
                          child: InkWell(
                            onTap: () {
                              context.read<ThemeCubit>().toggleTheme();
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: EdgeInsets.symmetric(
                                horizontal: isMobile ? 10 : 14,
                                vertical: isMobile ? 6 : 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.cardBackground,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 250),
                                    transitionBuilder: (child, anim) =>
                                        ScaleTransition(
                                          scale: anim,
                                          child: child,
                                        ),
                                    child: Icon(
                                      isDark
                                          ? Icons.nightlight_round
                                          : Icons.wb_sunny_rounded,
                                      key: ValueKey(isDark),
                                      size: 16,
                                      color: isDark
                                          ? const Color(0xFF38BDF8)
                                          : const Color(0xFFF59E0B),
                                    ),
                                  ),
                                  if (!isMobile) ...[
                                    const SizedBox(width: 8),
                                    Text(
                                      isDark ? 'Night' : 'Light',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    // User Profile Target
                    CompositedTransformTarget(
                      link: _layerLink,
                      child: InkWell(
                        onTap: _toggleUserMenu,
                        borderRadius: BorderRadius.circular(20),
                        child: AnimatedContainer(
                          duration: AnimationConstants.fast,
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.circular(19),
                            boxShadow: AppColors.cardShadow,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            widget.email.split('@').first[0].toUpperCase(),
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: isMobile ? 14 : 15,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getPageTitle(String navItem) {
    switch (navItem) {
      case 'sales':
        return 'Sales POS';
      case 'sync':
        return 'Cloud Sync';
      case 'settings':
        return 'Settings';
      default:
        return navItem.isEmpty
            ? ''
            : navItem[0].toUpperCase() + navItem.substring(1);
    }
  }
}
