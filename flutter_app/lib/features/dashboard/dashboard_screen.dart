import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/helpers/app_strings.dart';
import '../../shared/helpers/currency_formatter.dart';
import '../../shared/widgets/app_drawer.dart';
import '../../shared/widgets/connectivity_banner.dart';
import '../auth/auth_provider.dart';
import '../settings/locale_provider.dart';
import '../members/members_screen.dart';
import '../collection/savings_collection_screen.dart';
import '../collection/loan_collection_screen.dart';
import '../collection/collection_history_screen.dart';
import '../settlement/settlement_screen.dart';
import '../collection_sheet/collection_sheet_screen.dart';
import '../loan_application/loan_application_screen.dart';
import '../members/member_create_screen.dart';
import '../savings/savings_create_screen.dart';
import '../savings/savings_list_screen.dart';
import '../loans/loans_list_screen.dart';
import '../onboarding/onboarding_screen.dart';
import '../reports/reports_hub_screen.dart';
import 'dashboard_provider.dart';
import 'widgets/dashboard_hero_card.dart';
import 'widgets/dashboard_weekly_chart.dart';
import '../../core/theme/app_palette.dart';

export 'dashboard_provider.dart' show dashboardProvider;

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final dashboardAsync = ref.watch(dashboardProvider);
    final isBn = context.isBn;
    final userName = authState.user?.name ?? (context.l10n.fieldOfficer2);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: context.palette.blue600.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.account_balance_rounded, color: context.palette.blue600, size: 20),
            ),
            const SizedBox(width: 8),
            Text(
              context.l10n.appName,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: context.palette.slate900),
            ),
          ],
        ),
        elevation: 0,
        backgroundColor: context.palette.surface,
        iconTheme: IconThemeData(color: context.palette.slate900),
        actions: [
          const ConnectivityBanner(compact: true),
          IconButton(
            icon: const Icon(Icons.language_rounded, size: 22),
            tooltip: context.l10n.changeLanguage,
            onPressed: () => ref.read(localeProvider.notifier).toggle(),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, size: 22),
            tooltip: context.l10n.refresh,
            onPressed: () => ref.invalidate(dashboardProvider),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: PopupMenuButton<String>(
              icon: CircleAvatar(
                radius: 16,
                backgroundColor: context.palette.blue50,
                child: Text(
                  userName.isNotEmpty ? userName[0].toUpperCase() : 'O',
                  style: TextStyle(fontWeight: FontWeight.bold, color: context.palette.blue600, fontSize: 14),
                ),
              ),
              offset: const Offset(0, 45),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onSelected: (value) {
                if (value == 'logout') {
                  ref.read(authProvider.notifier).logout();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  enabled: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(userName, style: TextStyle(fontWeight: FontWeight.bold, color: context.palette.slate900)),
                      Text(authState.user?.email ?? (context.l10n.fieldOfficer2), style: TextStyle(fontSize: 12, color: context.palette.grey600)),
                      const Divider(),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      const Icon(Icons.logout_rounded, size: 18, color: Colors.red),
                      const SizedBox(width: 8),
                      Text(context.l10n.logout, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: dashboardAsync.when(
        loading: () => Center(
          child: CircularProgressIndicator(color: context.palette.blue600),
        ),
        error: (e, _) {
          final msg = e.toString().replaceFirst('Exception: ', '');
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.cloud_off_rounded, size: 48, color: Colors.red.shade600),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.failedToLoadDashboard,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.palette.grey800),
                  ),
                  const SizedBox(height: 8),
                  Text(msg, textAlign: TextAlign.center, style: TextStyle(color: context.palette.grey600, fontSize: 13)),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: () => ref.invalidate(dashboardProvider),
                    icon: const Icon(Icons.refresh),
                    label: Text(context.l10n.tryAgain),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.palette.blue600,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        data: (data) => Column(
          children: [
            const ConnectivityBanner(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async => ref.invalidate(dashboardProvider),
                color: context.palette.blue600,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  children: [
                    DashboardHeroCard(officerName: userName, data: data),
                    const SizedBox(height: 16),
                    _buildTodayKpiSection(context, data, isBn),
                    const SizedBox(height: 16),
                    _buildMonthKpiSection(context, data, isBn),
                    const SizedBox(height: 16),
                    _buildCreationHub(context, isBn),
                    const SizedBox(height: 16),
                    _buildCollectionHub(context, isBn),
                    const SizedBox(height: 16),
                    _buildKpiMetricsGrid(context, data, isBn),
                    const SizedBox(height: 16),
                    _buildManagementSection(context, isBn),
                    const SizedBox(height: 16),
                    DashboardWeeklyChart(data: data),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCreationHub(BuildContext context, bool isBn) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.add_circle_outline_rounded, size: 18, color: context.palette.slate900),
            const SizedBox(width: 6),
            Text(
              context.l10n.newRegistrationApply,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.palette.slate900),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Unified Onboarding Highlight Card
        InkWell(
          onTap: () => _navigate(context, const OnboardingScreen()),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E3A8A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: context.palette.blue900.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: context.palette.surface.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.how_to_reg_rounded, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            context.l10n.memberOnboarding,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: context.palette.sky400,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              context.l10n.allInOne2,
                              style: TextStyle(color: context.palette.slate900, fontSize: 9, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        context.l10n.registerMemberOpenAccountsIn1,
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white70, size: 14),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildCreateTile(
                context,
                title: context.l10n.newMember,
                subtitle: context.l10n.register,
                icon: Icons.person_add_rounded,
                color: context.palette.blue600,
                bgColor: context.palette.blue50,
                onTap: () => _navigate(context, const MemberCreateScreen()),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildCreateTile(
                context,
                title: context.l10n.openSavings,
                subtitle: context.l10n.newAccount,
                icon: Icons.account_balance_wallet_rounded,
                color: context.palette.teal600,
                bgColor: context.palette.teal50,
                onTap: () => _navigate(context, const SavingsCreateScreen()),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildCreateTile(
                context,
                title: context.l10n.applyLoan,
                subtitle: context.l10n.application,
                icon: Icons.monetization_on_rounded,
                color: context.palette.violet600,
                bgColor: context.palette.violet50,
                onTap: () => _navigate(context, const LoanApplicationScreen()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCreateTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: context.palette.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.palette.slate200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: bgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: context.palette.slate900),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10, color: context.palette.grey500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCollectionHub(BuildContext context, bool isBn) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.flash_on_rounded, size: 18, color: context.palette.blue600),
                const SizedBox(width: 6),
                Text(
                  context.l10n.collectionHub,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.palette.slate900),
                ),
              ],
            ),
            InkWell(
              onTap: () => _navigate(context, const CollectionHistoryScreen()),
              child: Text(
                context.l10n.history,
                style: TextStyle(color: context.palette.blue600, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildCollectionCategoryCard(
                context,
                title: context.l10n.savingsCollection,
                subtitle: context.l10n.collectDeposit2,
                icon: Icons.savings_rounded,
                primaryColor: context.palette.blue600,
                bgColor: context.palette.blue50,
                frequencies: ['daily', 'weekly', 'monthly'],
                isBn: isBn,
                onFrequencyTap: (freq) => _navigate(context, SavingsCollectionScreen(frequency: freq)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildCollectionCategoryCard(
                context,
                title: context.l10n.loanCollection2,
                subtitle: context.l10n.collectInstallment2,
                icon: Icons.monetization_on_rounded,
                primaryColor: context.palette.teal600,
                bgColor: context.palette.teal50,
                frequencies: ['daily', 'weekly', 'monthly'],
                isBn: isBn,
                onFrequencyTap: (freq) => _navigate(context, LoanCollectionScreen(frequency: freq)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildQuickActionStrip(
                context,
                title: context.l10n.collectionSheet,
                subtitle: context.l10n.bulkCenterEntry,
                icon: Icons.list_alt_rounded,
                iconColor: context.palette.indigo600,
                bgColor: context.palette.indigo50,
                onTap: () => _navigate(context, const CollectionSheetScreen()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildQuickActionStrip(
                context,
                title: context.l10n.cashSettlement2,
                subtitle: context.l10n.depositVaultCash,
                icon: Icons.receipt_long_rounded,
                iconColor: context.palette.amber600,
                bgColor: context.palette.amber50,
                onTap: () => _navigate(context, const SettlementScreen()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCollectionCategoryCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color primaryColor,
    required Color bgColor,
    required List<String> frequencies,
    required bool isBn,
    required Function(String) onFrequencyTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.palette.slate200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: primaryColor, size: 20),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: context.palette.slate900),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 10, color: context.palette.grey600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: context.palette.slate100),
          const SizedBox(height: 8),
          Row(
            children: frequencies.map((freq) {
              final label = freq == 'daily'
                  ? (context.l10n.daily)
                  : (freq == 'weekly' ? (context.l10n.weekly) : (context.l10n.monthly));
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: InkWell(
                    onTap: () => onFrequencyTap(freq),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: primaryColor.withValues(alpha: 0.2)),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: primaryColor,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionStrip(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.palette.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.palette.slate200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: context.palette.slate900),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 10, color: context.palette.grey600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayKpiSection(BuildContext context, Map<String, dynamic> data, bool isBn) {
    final todayLoanGiven = (data['today_loan_given'] ?? 0).toDouble();
    final todayLoanCollection = (data['today_loan_collection'] ?? 0).toDouble();
    final todaySavingsCollection = (data['today_savings_collection'] ?? 0).toDouble();
    final todaySavingsWithdraw = (data['today_savings_withdraw'] ?? 0).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.bolt_rounded, size: 20, color: context.palette.blue600),
                const SizedBox(width: 6),
                Text(
                  context.l10n.todaySActivities,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.palette.slate900),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: context.palette.blue50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.palette.blue200),
              ),
              child: Text(
                context.l10n.today4,
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: context.palette.blue600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildExecutiveKpiCard(context, 
                title: context.l10n.loanGiven,
                subtitle: context.l10n.disbursed,
                amount: todayLoanGiven,
                icon: Icons.outbox_rounded,
                accentColor: context.palette.violet600,
                bgColor: context.palette.violet50,
                borderColor: context.palette.violet200,
                onTap: () => _navigate(context, const LoansListScreen()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildExecutiveKpiCard(context, 
                title: context.l10n.loanCollection3,
                subtitle: context.l10n.repayment,
                amount: todayLoanCollection,
                icon: Icons.payments_rounded,
                accentColor: context.palette.emerald600,
                bgColor: context.palette.emerald50,
                borderColor: context.palette.emerald200,
                onTap: () => _navigate(context, const LoansListScreen()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildExecutiveKpiCard(context, 
                title: context.l10n.savingsDeposit,
                subtitle: context.l10n.deposit,
                amount: todaySavingsCollection,
                icon: Icons.savings_rounded,
                accentColor: context.palette.blue600,
                bgColor: context.palette.blue50,
                borderColor: context.palette.blue200,
                onTap: () => _navigate(context, const SavingsListScreen()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildExecutiveKpiCard(context, 
                title: context.l10n.savingsWithdraw,
                subtitle: context.l10n.withdrawal,
                amount: todaySavingsWithdraw,
                icon: Icons.account_balance_wallet_outlined,
                accentColor: context.palette.orange600,
                bgColor: context.palette.orange50,
                borderColor: context.palette.orange200,
                onTap: () => _navigate(context, const SavingsListScreen()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMonthKpiSection(BuildContext context, Map<String, dynamic> data, bool isBn) {
    final monthLoanGiven = (data['month_loan_given'] ?? 0).toDouble();
    final monthLoanCollection = (data['month_loan_collection'] ?? 0).toDouble();
    final monthSavingsCollection = (data['month_savings_collection'] ?? 0).toDouble();
    final monthSavingsWithdraw = (data['month_savings_withdraw'] ?? 0).toDouble();
    final monthNetSavings = (data['month_net_savings'] ?? (monthSavingsCollection - monthSavingsWithdraw)).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.calendar_month_rounded, size: 20, color: context.palette.indigo600),
                const SizedBox(width: 6),
                Text(
                  context.l10n.thisMonthSSummary,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.palette.slate900),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: context.palette.indigo50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: context.palette.indigo200),
              ),
              child: Text(
                context.l10n.monthToDate,
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: context.palette.indigo600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildExecutiveKpiCard(context, 
                title: context.l10n.monthLoanGiven2,
                subtitle: context.l10n.disbursedMtd,
                amount: monthLoanGiven,
                icon: Icons.trending_up_rounded,
                accentColor: context.palette.violet700,
                bgColor: context.palette.violet50,
                borderColor: context.palette.violet200,
                onTap: () => _navigate(context, const LoansListScreen()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildExecutiveKpiCard(context, 
                title: context.l10n.monthLoanRepaid,
                subtitle: context.l10n.repaidMtd,
                amount: monthLoanCollection,
                icon: Icons.check_circle_outline_rounded,
                accentColor: context.palette.emerald600,
                bgColor: context.palette.emerald50,
                borderColor: context.palette.emerald200,
                onTap: () => _navigate(context, const LoansListScreen()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildExecutiveKpiCard(context, 
                title: context.l10n.monthSavings2,
                subtitle: context.l10n.savingsMtd,
                amount: monthSavingsCollection,
                icon: Icons.account_balance_wallet_rounded,
                accentColor: context.palette.sky600,
                bgColor: context.palette.sky50,
                borderColor: context.palette.sky200,
                onTap: () => _navigate(context, const SavingsListScreen()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildExecutiveKpiCard(context, 
                title: context.l10n.monthWithdraw2,
                subtitle: context.l10n.withdrawnMtd,
                amount: monthSavingsWithdraw,
                icon: Icons.arrow_circle_down_rounded,
                accentColor: context.palette.red600,
                bgColor: context.palette.red50,
                borderColor: context.palette.red200,
                onTap: () => _navigate(context, const SavingsListScreen()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Net Savings Growth Banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: monthNetSavings >= 0
                  ? [const Color(0xFFECFDF5), const Color(0xFFD1FAE5)]
                  : [const Color(0xFFFEF2F2), const Color(0xFFFEE2E2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: monthNetSavings >= 0 ? context.palette.emerald200 : context.palette.red200,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: monthNetSavings >= 0 ? context.palette.emerald600 : context.palette.red600,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      monthNetSavings >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.netSavingsGrowthMtd,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: context.palette.slate900),
                      ),
                      Text(
                        context.l10n.depositsWithdrawalsNetGain,
                        style: TextStyle(fontSize: 10, color: context.palette.grey600),
                      ),
                    ],
                  ),
                ],
              ),
              Text(
                (monthNetSavings >= 0 ? '+' : '') + CurrencyFormatter.simple(monthNetSavings),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: monthNetSavings >= 0 ? context.palette.emerald700 : context.palette.red700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExecutiveKpiCard(BuildContext context, {
    required String title,
    required String subtitle,
    required double amount,
    required IconData icon,
    required Color accentColor,
    required Color bgColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: context.palette.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: accentColor, size: 18),
                ),
                Icon(Icons.chevron_right_rounded, color: context.palette.grey400, size: 16),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              CurrencyFormatter.simple(amount),
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w900,
                color: accentColor,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: context.palette.slate900),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 10, color: context.palette.grey500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiMetricsGrid(BuildContext context, Map<String, dynamic> data, bool isBn) {
    final assignedMembers = data['assigned_members'] ?? 0;
    final activeSavings = data['active_savings_accounts'] ?? 0;
    final overdueLoans = data['overdue_loans'] ?? 0;
    final totalSavings = (data['total_savings_balance'] ?? 0).toDouble();
    final totalOutstanding = (data['total_loan_outstanding'] ?? 0).toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.pie_chart_rounded, size: 18, color: context.palette.slate900),
            const SizedBox(width: 6),
            Text(
              context.l10n.portfolioOverview,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.palette.slate900),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                context,
                title: context.l10n.totalSavings,
                value: CurrencyFormatter.simple(totalSavings),
                subtitle: '$activeSavings ${context.l10n.activeAccounts}',
                icon: Icons.account_balance_wallet_rounded,
                color: context.palette.teal600,
                bgColor: context.palette.teal50,
                onTap: () => _navigate(context, const SavingsListScreen()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricTile(
                context,
                title: context.l10n.loanPortfolio,
                value: CurrencyFormatter.simple(totalOutstanding),
                subtitle: context.l10n.outstandingPortfolio,
                icon: Icons.monetization_on_rounded,
                color: context.palette.violet600,
                bgColor: context.palette.violet50,
                onTap: () => _navigate(context, const LoansListScreen()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildMetricTile(
                context,
                title: context.l10n.members2,
                value: '$assignedMembers',
                subtitle: context.l10n.assignedMembers,
                icon: Icons.people_alt_rounded,
                color: context.palette.blue600,
                bgColor: context.palette.blue50,
                onTap: () => _navigate(context, const MembersScreen()),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricTile(
                context,
                title: context.l10n.overdueLoans,
                value: '$overdueLoans',
                subtitle: overdueLoans > 0
                    ? (context.l10n.actionRequired)
                    : (context.l10n.allLoansRegular),
                icon: Icons.warning_amber_rounded,
                color: overdueLoans > 0 ? context.palette.red600 : context.palette.slate500,
                bgColor: overdueLoans > 0 ? context.palette.red50 : context.palette.slate100,
                onTap: () => _navigate(context, const LoansListScreen()),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMetricTile(
    BuildContext context, {
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.palette.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: context.palette.slate200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(8)),
                  child: Icon(icon, color: color, size: 18),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: context.palette.slate900),
            ),
            Text(
              subtitle,
              style: TextStyle(fontSize: 10, color: context.palette.grey500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildManagementSection(BuildContext context, bool isBn) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.quickNavigation,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: context.palette.slate900),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: context.palette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: context.palette.slate200),
          ),
          child: Column(
            children: [
              _buildNavRow(
                context,
                title: context.l10n.memberDirectory,
                subtitle: context.l10n.searchMembersDetails,
                icon: Icons.person_search_rounded,
                iconColor: context.palette.blue600,
                onTap: () => _navigate(context, const MembersScreen()),
              ),
              Divider(height: 1, indent: 56, color: context.palette.slate100),
              _buildNavRow(
                context,
                title: context.l10n.savingsAccounts,
                subtitle: context.l10n.viewAllSavingsAccounts,
                icon: Icons.account_balance_wallet_outlined,
                iconColor: context.palette.teal600,
                onTap: () => _navigate(context, const SavingsListScreen()),
              ),
              Divider(height: 1, indent: 56, color: context.palette.slate100),
              _buildNavRow(
                context,
                title: context.l10n.activeLoans,
                subtitle: context.l10n.repaymentInstallmentDetails,
                icon: Icons.monetization_on_outlined,
                iconColor: context.palette.orange600,
                onTap: () => _navigate(context, const LoansListScreen()),
              ),
              Divider(height: 1, indent: 56, color: context.palette.slate100),
              _buildNavRow(
                context,
                title: context.l10n.collectionHistoryReceipts,
                subtitle: context.l10n.viewLogsMoneyReceipts,
                icon: Icons.history_rounded,
                iconColor: context.palette.violet600,
                onTap: () => _navigate(context, const CollectionHistoryScreen()),
              ),
              Divider(height: 1, indent: 56, color: context.palette.slate100),
              _buildNavRow(
                context,
                title: context.l10n.reports,
                subtitle: isBn ? 'সঞ্চয়, ঋণ, সদস্য, এলাকা ও ক্যাশ রিপোর্ট' : 'Summary, savings, loans, members & areas',
                icon: Icons.bar_chart_rounded,
                iconColor: context.palette.blue600,
                onTap: () => _navigate(context, const ReportsHubScreen()),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNavRow(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: context.palette.slate900)),
                  Text(subtitle, style: TextStyle(fontSize: 11, color: context.palette.grey500)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: context.palette.slate400, size: 20),
          ],
        ),
      ),
    );
  }

  void _navigate(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }
}
