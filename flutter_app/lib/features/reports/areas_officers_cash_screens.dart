import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/helpers/currency_formatter.dart';
import '../../shared/helpers/date_formatter.dart';
import '../../shared/widgets/app_error_widget.dart';
import '../../shared/widgets/app_loading_indicator.dart';
import '../../shared/widgets/empty_state.dart';
import 'reports_provider.dart';
import 'widgets/report_compact_widgets.dart';

class AreasReportScreen extends ConsumerWidget {
  const AreasReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBn = Localizations.localeOf(context).languageCode == 'bn';
    final sem = context.semanticColors;
    final colors = context.colors;
    final async = ref.watch(areasReportProvider);

    return Scaffold(
      appBar: AppBar(title: Text(isBn ? 'এলাকাভিত্তিক রিপোর্ট' : 'Area Report')),
      body: async.when(
        loading: () => const AppLoadingIndicator(),
        error: (e, _) => AppErrorWidget(error: e, onRetry: () => ref.invalidate(areasReportProvider)),
        data: (data) {
          final areas = List<Map<String, dynamic>>.from((data['areas'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)));
          if (areas.isEmpty) return EmptyState(icon: Icons.location_on_outlined, message: isBn ? 'কোনো এলাকা নেই' : 'No areas found');

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(areasReportProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: areas.length,
              itemBuilder: (_, i) {
                final a = areas[i];
                return ReportCompactCard(
                  title: '${a['name'] ?? ''} (${a['code'] ?? ''})',
                  badge: '${a['members_count'] ?? 0} ${isBn ? 'সদস্য' : 'members'}',
                  metrics: [
                    (label: isBn ? 'সঞ্চয় স্থিতি' : 'Savings', value: CurrencyFormatter.format((a['savings_balance'] ?? 0) as num), color: sem.success),
                    (label: isBn ? 'ঋণ বিতরণ' : 'Disbursed', value: CurrencyFormatter.format((a['loans_disbursed'] ?? 0) as num), color: colors.primary),
                    (label: isBn ? 'বকেয়া ঋণ' : 'Outstanding', value: CurrencyFormatter.format((a['outstanding'] ?? 0) as num), color: sem.warning),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class OfficersReportScreen extends ConsumerWidget {
  const OfficersReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isBn = Localizations.localeOf(context).languageCode == 'bn';
    final sem = context.semanticColors;
    final colors = context.colors;
    final async = ref.watch(officersReportProvider);

    return Scaffold(
      appBar: AppBar(title: Text(isBn ? 'অফিসার রিপোর্ট' : 'Officer Report')),
      body: async.when(
        loading: () => const AppLoadingIndicator(),
        error: (e, _) => AppErrorWidget(error: e, onRetry: () => ref.invalidate(officersReportProvider)),
        data: (data) {
          final officers = List<Map<String, dynamic>>.from((data['officers'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)));
          if (officers.isEmpty) return EmptyState(icon: Icons.badge_outlined, message: isBn ? 'কোনো অফিসার নেই' : 'No officers found');

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(officersReportProvider),
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: officers.length,
              itemBuilder: (_, i) {
                final o = officers[i];
                return ReportCompactCard(
                  title: (o['name'] ?? '').toString(),
                  badge: '${o['members_count'] ?? 0} ${isBn ? 'সদস্য' : 'members'}',
                  metrics: [
                    (label: isBn ? 'সঞ্চয় আদায়' : 'Savings', value: CurrencyFormatter.format((o['savings_collected'] ?? 0) as num), color: sem.success),
                    (label: isBn ? 'ঋণ আদায়' : 'Loans', value: CurrencyFormatter.format((o['loan_collected'] ?? 0) as num), color: colors.primary),
                    (label: isBn ? 'আজকের বকেয়া' : 'Due Today', value: CurrencyFormatter.format((o['due_today'] ?? 0) as num), color: sem.danger),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class CashReportScreen extends ConsumerStatefulWidget {
  const CashReportScreen({super.key});

  @override
  ConsumerState<CashReportScreen> createState() => _CashReportScreenState();
}

class _CashReportScreenState extends ConsumerState<CashReportScreen> {
  DateTime _dateFrom = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _dateTo = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final isBn = Localizations.localeOf(context).languageCode == 'bn';
    final sem = context.semanticColors;
    final colors = context.colors;
    final filter = ReportDateFilter(dateFrom: DateFormatter.api(_dateFrom), dateTo: DateFormatter.api(_dateTo));
    final async = ref.watch(cashReportProvider(filter));

    return Scaffold(
      appBar: AppBar(title: Text(isBn ? 'ক্যাশ রিপোর্ট' : 'Cash Report')),
      body: Column(
        children: [
          ReportDatePresetBar(
            dateFrom: _dateFrom,
            dateTo: _dateTo,
            onChanged: (f, t) => setState(() {
              _dateFrom = f;
              _dateTo = t;
            }),
          ),
          Expanded(
            child: async.when(
              loading: () => const AppLoadingIndicator(),
              error: (e, _) => AppErrorWidget(error: e, onRetry: () => ref.invalidate(cashReportProvider(filter))),
              data: (data) {
                final s = Map<String, dynamic>.from(data['summary'] ?? {});
                final txns = List<Map<String, dynamic>>.from((data['transactions'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)));

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(cashReportProvider(filter)),
                  child: ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      ReportKpiGrid(items: [
                        ReportKpiItem(label: isBn ? 'ক্যাশ ইন' : 'Cash In', value: CurrencyFormatter.format((s['cash_in'] ?? 0) as num), color: sem.success),
                        ReportKpiItem(label: isBn ? 'ক্যাশ আউট' : 'Cash Out', value: CurrencyFormatter.format((s['cash_out'] ?? 0) as num), color: sem.danger),
                        ReportKpiItem(label: isBn ? 'মোট আয়' : 'Income', value: CurrencyFormatter.format((s['income'] ?? 0) as num), color: colors.primary),
                        ReportKpiItem(label: isBn ? 'মোট ব্যয়' : 'Expenses', value: CurrencyFormatter.format((s['expenses'] ?? 0) as num), color: sem.warning),
                      ]),
                      const SizedBox(height: 12),
                      Text(isBn ? 'সাম্প্রতিক লেনদেন' : 'Recent Transactions', style: TextStyle(fontWeight: FontWeight.bold, color: colors.onSurface)),
                      const SizedBox(height: 8),
                      if (txns.isEmpty)
                        EmptyState(icon: Icons.receipt_long_outlined, message: isBn ? 'কোনো লেনদেন নেই' : 'No cash transactions')
                      else
                        ...txns.map((t) {
                          final isIn = t['direction'] == 'in';
                          return Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: colors.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: sem.borderSubtle),
                            ),
                            child: Row(
                              children: [
                                Icon(isIn ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded, size: 18, color: isIn ? sem.success : sem.danger),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text((t['type'] ?? '').toString().replaceAll('_', ' ').toUpperCase(),
                                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: colors.onSurface)),
                                      Text('${t['txn_no'] ?? ''} • ${t['date'] ?? ''}', style: TextStyle(fontSize: 11, color: sem.textMuted)),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${isIn ? '+' : '-'}${CurrencyFormatter.format((t['amount'] ?? 0) as num)}',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: isIn ? sem.success : sem.danger),
                                ),
                              ],
                            ),
                          );
                        }),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
