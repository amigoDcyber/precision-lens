import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppTheme.background : AppTheme.surfaceLight;
    final activeColor = isDark ? AppTheme.accent : AppTheme.accentLight;
    final inactiveColor =
        isDark ? AppTheme.onSurfaceMuted : AppTheme.onSurfaceMutedLight;

    return Container(
      decoration: BoxDecoration(
        color: bgColor.withAlpha(230),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        border: Border(
          top: BorderSide(
            color: isDark
                ? Colors.white.withAlpha(13)
                : Colors.black.withAlpha(13),
          ),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: onTap,
          backgroundColor: Colors.transparent,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: activeColor,
          unselectedItemColor: inactiveColor,
          selectedLabelStyle: AppTheme.interMedium(12),
          unselectedLabelStyle: AppTheme.interMedium(12),
          items: [
            _buildNavItem(
              icon: Icons.filter_center_focus,
              label: 'Scan',
              isActive: currentIndex == 0,
            ),
            _buildNavItem(
              icon: Icons.history,
              label: 'History',
              isActive: currentIndex == 1,
            ),
            _buildNavItem(
              icon: Icons.settings,
              label: 'Settings',
              isActive: currentIndex == 2,
            ),
          ],
        ),
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem({
    required IconData icon,
    required String label,
    required bool isActive,
  }) {
    return BottomNavigationBarItem(
      icon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: isActive
            ? BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primary, AppTheme.primaryEnd],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withAlpha(77),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              )
            : null,
        child: Icon(
          icon,
          size: isActive ? 24 : 22,
        ),
      ),
      label: label,
    );
  }
}
