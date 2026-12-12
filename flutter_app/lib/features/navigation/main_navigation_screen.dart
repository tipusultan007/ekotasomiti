import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/helpers/app_strings.dart';
import '../../shared/widgets/app_logo.dart';
import '../dashboard/dashboard_screen.dart';
import '../collection/savings_collection_screen.dart';
import '../collection/loan_collection_screen.dart';
import '../members/members_screen.dart';
import '../settlement/settlement_screen.dart';
import '../../shared/widgets/app_bottom_nav.dart';
import '../../core/theme/app_palette.dart';

final bottomNavIndexProvider = StateProvider<int>((ref) => 0);

class MainNavigationScreen extends ConsumerWidget {
  const MainNavigationScreen({super.key});

  Future<bool?> _showExitConfirmDialog(BuildContext context) {
    final l10n = context.l10n;
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: context.palette.surface,
        contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLogo(size: 64, borderRadius: 16),
            const SizedBox(height: 16),
            Text(
              l10n.exitAppTitle,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: context.palette.slate900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.exitAppMsg,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: context.palette.grey600,
                height: 1.4,
              ),
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    side: BorderSide(color: context.palette.grey300),
                  ),
                  child: Text(l10n.cancel, style: TextStyle(fontWeight: FontWeight.w600, color: context.palette.slate600)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.palette.red600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: Text(l10n.exitApp, style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(bottomNavIndexProvider);

    final List<Widget> screens = [
      const DashboardScreen(),
      const SavingsCollectionScreen(frequency: 'daily'),
      const LoanCollectionScreen(frequency: 'daily'),
      const MembersScreen(),
      const SettlementScreen(),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (currentIndex != 0) {
          ref.read(bottomNavIndexProvider.notifier).state = 0;
        } else {
          final shouldExit = await _showExitConfirmDialog(context);
          if (shouldExit == true) {
            await SystemNavigator.pop();
          }
        }
      },
      child: Scaffold(
        body: IndexedStack(
          index: currentIndex,
          children: screens,
        ),
        bottomNavigationBar: const AppBottomNav(),
      ),
    );
  }
}
