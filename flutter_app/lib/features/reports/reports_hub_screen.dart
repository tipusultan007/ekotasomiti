import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../auth/auth_provider.dart';
import '../collection/collection_history_screen.dart';
import 'areas_officers_cash_screens.dart';
import 'loans_report_screen.dart';
import 'members_report_screen.dart';
import 'monthly_sheet_report_screen.dart';
import 'savings_report_screen.dart';
import 'summary_report_screen.dart';

class ReportsHubScreen extends ConsumerWidget {
  const ReportsHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBn = Localizations.localeOf(context).languageCode == 'bn';
    final colors = context.colors;
    final sem = context.semanticColors;
    final role = (ref.watch(authProvider).user?.role ?? 'field_officer').toLowerCase();
    final canViewCash = ['super_admin', 'admin', 'manager', 'cashier', 'accountant'].contains(role);

    final tiles = <({String title, String subtitle, IconData icon, Color color, Widget page})>[
      (
        title: isBn ? 'আর্থিক সারসংক্ষেপ' : 'Financial Summary',
        subtitle: isBn ? 'সঞ্চয় ও ঋণ প্রবাহ' : 'Savings & loan overview',
        icon: Icons.pie_chart_rounded,
        color: colors.primary,
        page: const SummaryReportScreen(),
      ),
      (
        title: isBn ? 'সঞ্চয় রিপোর্ট' : 'Savings Report',
        subtitle: isBn ? 'জমা, উত্তোলন ও স্থিতি' : 'Deposits & balances',
        icon: Icons.savings_rounded,
        color: sem.success,
        page: const SavingsReportScreen(),
      ),
      (
        title: isBn ? 'ঋণ রিপোর্ট' : 'Loans Report',
        subtitle: isBn ? 'বিতরণ, আদায় ও খেলাপি' : 'Disbursed & overdue',
        icon: Icons.monetization_on_rounded,
        color: sem.warning,
        page: const LoansReportScreen(),
      ),
      (
        title: isBn ? 'কালেকশন হিস্ট্রি' : 'Collections',
        subtitle: isBn ? 'তারিখ অনুযায়ী আদায়' : 'Itemized collections',
        icon: Icons.history_rounded,
        color: sem.info,
        page: const CollectionHistoryScreen(),
      ),
      (
        title: isBn ? 'সদস্য রিপোর্ট' : 'Members Report',
        subtitle: isBn ? 'স্ট্যাটাস ও সঞ্চয় স্থিতি' : 'Status & balances',
        icon: Icons.people_alt_rounded,
        color: colors.secondary,
        page: const MembersReportScreen(),
      ),
      (
        title: isBn ? 'এলাকা রিপোর্ট' : 'Area Report',
        subtitle: isBn ? 'এলাকাভিত্তিক হিসাব' : 'By working area',
        icon: Icons.location_on_rounded,
        color: sem.info,
        page: const AreasReportScreen(),
      ),
      (
        title: isBn ? 'অফিসার রিপোর্ট' : 'Officer Report',
        subtitle: isBn ? 'অফিসার পারফরম্যান্স' : 'Officer scorecard',
        icon: Icons.badge_rounded,
        color: colors.primary,
        page: const OfficersReportScreen(),
      ),
      (
        title: isBn ? 'মাসিক শিট' : 'Monthly Sheet',
        subtitle: isBn ? 'দিনভিত্তিক ক্যালেন্ডার' : 'Day-by-day calendar',
        icon: Icons.calendar_month_rounded,
        color: sem.success,
        page: const MonthlySheetReportScreen(),
      ),
      if (canViewCash)
        (
          title: isBn ? 'ক্যাশ রিপোর্ট' : 'Cash Report',
          subtitle: isBn ? 'আয়, ব্যয় ও নগদ' : 'Cash in/out & expenses',
          icon: Icons.account_balance_wallet_rounded,
          color: sem.danger,
          page: const CashReportScreen(),
        ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(isBn ? 'রিপোর্টসমূহ' : 'Reports')),
      body: GridView.builder(
        padding: const EdgeInsets.all(14),
        itemCount: tiles.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.32,
        ),
        itemBuilder: (_, i) {
          final t = tiles[i];
          return InkWell(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => t.page)),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: sem.borderSubtle),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: t.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(t.icon, color: t.color, size: 22),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: colors.onSurface),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        t.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, color: sem.textMuted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
