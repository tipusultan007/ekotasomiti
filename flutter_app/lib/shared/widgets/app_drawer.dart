import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app_logo.dart';
import 'language_switch_button.dart';
import 'pending_sync_sheet.dart';
import '../../shared/helpers/app_strings.dart';
import '../../features/auth/auth_provider.dart';
import '../../features/navigation/main_navigation_screen.dart';
import '../../features/savings/savings_list_screen.dart';
import '../../features/loans/loans_list_screen.dart';
import '../../features/collection/collection_history_screen.dart';
import '../../features/collection_sheet/collection_sheet_screen.dart';
import '../../features/loan_application/loan_application_screen.dart';
import '../../features/reports/reports_hub_screen.dart';
import '../../features/settings/theme_provider.dart';
import '../../features/members/member_create_screen.dart';
import '../../features/savings/savings_create_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../shared/helpers/date_formatter.dart';
import '../../core/offline/sync_service.dart';
import '../../core/theme/app_palette.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final l10n = context.l10n;
    final userName = user?.name ?? l10n.fieldOfficer;
    final userPhone = user?.phone ?? '';
    // Highlight a bottom-tab item only when the drawer is open on the main (tabbed) screen.
    final onMainScreen = ModalRoute.of(context)?.isFirst ?? true;
    final currentTab = ref.watch(bottomNavIndexProvider);
    bool isTab(int index) => onMainScreen && currentTab == index;

    return Drawer(
      backgroundColor: context.palette.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Executive Gradient Header
          _buildHeader(context, userName, userPhone, user?.role, l10n),
          // Scrollable Menu List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              children: [
                _buildSectionHeader(context, l10n.mainMenu),
                _buildDrawerItem(
                  context,
                  title: l10n.dashboard,
                  icon: Icons.dashboard_rounded,
                  color: context.palette.blue600,
                  selected: isTab(0),
                  onTap: () => _selectTab(context, ref, 0),
                ),
                _buildDrawerItem(
                  context,
                  title: l10n.reports,
                  icon: Icons.bar_chart_rounded,
                  color: context.palette.blue600,
                  onTap: () => _push(context, const ReportsHubScreen()),
                ),

                _buildSectionHeader(context, l10n.collectionAndRecovery),
                _buildDrawerItem(
                  context,
                  title: l10n.savingsCollection,
                  icon: Icons.savings_rounded,
                  color: context.palette.teal600,
                  badge: l10n.daily,
                  selected: isTab(1),
                  onTap: () => _selectTab(context, ref, 1),
                ),
                _buildDrawerItem(
                  context,
                  title: l10n.loanCollection,
                  icon: Icons.monetization_on_rounded,
                  color: context.palette.teal600,
                  badge: l10n.daily,
                  selected: isTab(2),
                  onTap: () => _selectTab(context, ref, 2),
                ),
                _buildDrawerItem(
                  context,
                  title: l10n.collectionSheet,
                  icon: Icons.list_alt_rounded,
                  color: context.palette.teal600,
                  onTap: () => _push(context, const CollectionSheetScreen()),
                ),
                _buildDrawerItem(
                  context,
                  title: l10n.collectionHistory,
                  icon: Icons.history_rounded,
                  color: context.palette.teal600,
                  onTap: () => _push(context, const CollectionHistoryScreen()),
                ),
                _buildDrawerItem(
                  context,
                  title: l10n.cashSettlement,
                  icon: Icons.receipt_long_rounded,
                  color: context.palette.teal600,
                  selected: isTab(4),
                  onTap: () => _selectTab(context, ref, 4),
                ),

                _buildSectionHeader(context, l10n.drawerMembersAndAccounts),
                _buildDrawerItem(
                  context,
                  title: l10n.memberList,
                  icon: Icons.people_alt_rounded,
                  color: context.palette.indigo600,
                  selected: isTab(3),
                  onTap: () => _selectTab(context, ref, 3),
                ),
                _buildDrawerItem(
                  context,
                  title: l10n.savingsAccounts,
                  icon: Icons.account_balance_wallet_outlined,
                  color: context.palette.indigo600,
                  onTap: () => _push(context, const SavingsListScreen()),
                ),
                _buildDrawerItem(
                  context,
                  title: l10n.activeLoans,
                  icon: Icons.assessment_outlined,
                  color: context.palette.indigo600,
                  onTap: () => _push(context, const LoansListScreen()),
                ),

                _buildSectionHeader(context, l10n.drawerOpenNew),
                _buildDrawerItem(
                  context,
                  title: l10n.memberOnboarding,
                  icon: Icons.how_to_reg_rounded,
                  color: context.palette.emerald600,
                  badge: l10n.allInOne,
                  onTap: () => _push(context, const OnboardingScreen()),
                ),
                _buildDrawerItem(
                  context,
                  title: l10n.createMember,
                  icon: Icons.person_add_rounded,
                  color: context.palette.emerald600,
                  onTap: () => _push(context, const MemberCreateScreen()),
                ),
                _buildDrawerItem(
                  context,
                  title: l10n.createSavings,
                  icon: Icons.account_balance_wallet_rounded,
                  color: context.palette.emerald600,
                  onTap: () => _push(context, const SavingsCreateScreen()),
                ),
                _buildDrawerItem(
                  context,
                  title: l10n.newLoanApplication,
                  icon: Icons.post_add_rounded,
                  color: context.palette.emerald600,
                  onTap: () => _push(context, const LoanApplicationScreen()),
                ),

                _buildSectionHeader(context, l10n.drawerSettings),
                Container(
                  decoration: BoxDecoration(
                    color: context.palette.slate50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: context.palette.slate200),
                  ),
                  child: Column(
                    children: [
                      _buildSettingRow(
                        context,
                        icon: Icons.translate_rounded,
                        title: l10n.language,
                        trailing: const LanguageSwitchButton(),
                      ),
                      Divider(height: 1, color: context.palette.slate200),
                      Builder(
                        builder: (ctx) {
                          final isDark = Theme.of(ctx).brightness == Brightness.dark;
                          return _buildSettingRow(
                            ctx,
                            icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                            title: l10n.drawerDarkMode,
                            trailing: Switch.adaptive(
                              value: isDark,
                              onChanged: (_) => ref.read(themeModeProvider.notifier).toggleDark(isDark),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          // Footer with App Version & Logout
          _buildFooter(context, ref, l10n),
        ],
      ),
    );
  }

  String _formatRole(String role, AppLocalizations l10n) {
    switch (role.toLowerCase()) {
      case 'super_admin':
        return 'Super Admin';
      case 'admin':
        return 'Admin';
      case 'manager':
        return 'Manager';
      case 'cashier':
        return 'Cashier';
      case 'accountant':
        return 'Accountant';
      case 'field_officer':
        return l10n.fieldOfficer;
      default:
        return role.replaceAll('_', ' ').toUpperCase();
    }
  }

  Widget _buildHeader(BuildContext context, String userName, String userPhone, String? userRole, AppLocalizations l10n) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        18,
        MediaQuery.of(context).padding.top + 16,
        18,
        18,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // App Logo & Organization Title
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const AppLogo(size: 32, borderRadius: 8, showShadow: false),
                  const SizedBox(width: 10),
                  Text(
                    l10n.appName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      letterSpacing: 1.0,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: context.palette.blue500.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.palette.blue500.withValues(alpha: 0.4)),
                ),
                child: Text(
                  userRole != null ? _formatRole(userRole, l10n) : l10n.fieldOfficer,
                  style: TextStyle(color: context.palette.blue300, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // Officer Avatar & Info
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: context.palette.blue600,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 6,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  userName.isNotEmpty ? userName[0].toUpperCase() : 'O',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    if (userPhone.isNotEmpty)
                      Row(
                        children: [
                          const Icon(Icons.phone_outlined, size: 12, color: Colors.white70),
                          const SizedBox(width: 4),
                          Text(
                            userPhone,
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      )
                    else
                      Text(
                        DateFormatter.display(DateTime.now()),
                        style: const TextStyle(color: Colors.white60, fontSize: 11),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, top: 14, bottom: 6),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: context.palette.slate400,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    String? badge,
    bool selected = false,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 2),
      decoration: BoxDecoration(
        color: selected ? color.withValues(alpha: 0.1) : null,
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    color: selected ? color : context.palette.slate800,
                  ),
                ),
              ),
              if (badge != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
              ],
              Icon(Icons.chevron_right_rounded, size: 18, color: context.palette.slate300),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingRow(BuildContext context, {required IconData icon, required String title, required Widget trailing}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: context.palette.slate500),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: context.palette.slate700),
            ),
          ),
          trailing,
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context, WidgetRef ref, AppLocalizations l10n) {
    final syncState = ref.watch(syncServiceProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.palette.slate100)),
      ),
      child: Column(
        children: [
          // Connection & Sync Section
          InkWell(
            onTap: () {
              if (syncState.pendingCount > 0) {
                Navigator.pop(context);
                PendingSyncSheet.show(context);
              } else {
                ref.read(syncServiceProvider.notifier).checkConnection().then((online) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(online
                            ? context.l10n.internetConnectionIsOn
                            : context.l10n.noConnectionToTheServerOffline),
                        backgroundColor: online ? context.palette.green600 : context.palette.amber700,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                });
              }
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: syncState.isOnline ? context.palette.green50 : context.palette.amber50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: syncState.isOnline ? context.palette.green200 : context.palette.amber200,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    syncState.isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                    size: 16,
                    color: syncState.isOnline ? context.palette.green600 : context.palette.amber600,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      syncState.isOnline ? l10n.onlineMode : l10n.offlineMode,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: syncState.isOnline ? context.palette.green700 : context.palette.amber700,
                      ),
                    ),
                  ),
                  if (syncState.pendingCount > 0)
                    InkWell(
                      onTap: syncState.isSyncing
                          ? null
                          : () async {
                              final messenger = ScaffoldMessenger.of(context);
                              final result = await ref.read(syncServiceProvider.notifier).syncPendingTransactions();
                              messenger.showSnackBar(
                                SnackBar(
                                  content: Text(result.message),
                                  backgroundColor: result.synced > 0 ? context.palette.green600 : context.palette.amber600,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            },
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: context.palette.blue600,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (syncState.isSyncing)
                              const SizedBox(
                                width: 10,
                                height: 10,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              )
                            else
                              const Icon(Icons.sync_rounded, size: 12, color: Colors.white),
                            const SizedBox(width: 4),
                            Text(
                              'Sync (${syncState.pendingCount})',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    ref.read(authProvider.notifier).logout();
                  },
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: context.palette.red50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: context.palette.red200),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.logout_rounded, size: 16, color: context.palette.red600),
                        const SizedBox(width: 6),
                        Text(
                          l10n.logout,
                          style: TextStyle(
                            color: context.palette.red600,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _selectTab(BuildContext context, WidgetRef ref, int index) {
    Navigator.pop(context);
    Navigator.of(context).popUntil((route) => route.isFirst);
    ref.read(bottomNavIndexProvider.notifier).state = index;
  }

  void _push(BuildContext context, Widget page) {
    Navigator.pop(context);
    Navigator.of(context).popUntil((route) => route.isFirst);
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }
}
