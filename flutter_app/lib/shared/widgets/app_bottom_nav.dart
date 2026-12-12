import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/helpers/app_strings.dart';
import '../../features/navigation/main_navigation_screen.dart';

class AppBottomNav extends ConsumerWidget {
  final int? currentIndex;

  const AppBottomNav({super.key, this.currentIndex});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int activeIndex = currentIndex ?? ref.watch(bottomNavIndexProvider);
    final l10n = context.l10n;
    final colors = context.colors;
    final sem = context.semanticColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
        border: Border(
          top: BorderSide(color: sem.borderSubtle, width: 1.5),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                context,
                ref: ref,
                index: 0,
                currentIndex: activeIndex,
                icon: Icons.dashboard_outlined,
                activeIcon: Icons.dashboard_rounded,
                label: l10n.navHome,
                activeColor: colors.primary,
              ),
              _buildNavItem(
                context,
                ref: ref,
                index: 1,
                currentIndex: activeIndex,
                icon: Icons.savings_outlined,
                activeIcon: Icons.savings_rounded,
                label: l10n.navSavings,
                activeColor: colors.primary,
              ),
              _buildNavItem(
                context,
                ref: ref,
                index: 2,
                currentIndex: activeIndex,
                icon: Icons.monetization_on_outlined,
                activeIcon: Icons.monetization_on_rounded,
                label: l10n.navLoans,
                activeColor: sem.success,
              ),
              _buildNavItem(
                context,
                ref: ref,
                index: 3,
                currentIndex: activeIndex,
                icon: Icons.people_outline_rounded,
                activeIcon: Icons.people_alt_rounded,
                label: l10n.navMembers,
                activeColor: colors.secondary,
              ),
              _buildNavItem(
                context,
                ref: ref,
                index: 4,
                currentIndex: activeIndex,
                icon: Icons.receipt_long_outlined,
                activeIcon: Icons.receipt_long_rounded,
                label: l10n.navClosing,
                activeColor: sem.warning,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required WidgetRef ref,
    required int index,
    required int? currentIndex,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required Color activeColor,
  }) {
    final isSelected = index == currentIndex;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          // If tapped on a pushed sub-route, pop to the root navigation screen first
          if (Navigator.canPop(context)) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
          ref.read(bottomNavIndexProvider.notifier).state = index;
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? activeColor.withValues(alpha: 0.12) : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  isSelected ? activeIcon : icon,
                  color: isSelected ? activeColor : context.semanticColors.textMuted,
                  size: 22,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? activeColor : context.semanticColors.textMuted,
                  letterSpacing: isSelected ? -0.2 : 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
