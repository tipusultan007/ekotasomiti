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

class SavingsReportScreen extends ConsumerStatefulWidget {
  const SavingsReportScreen({super.key});

  @override
  ConsumerState<SavingsReportScreen> createState() => _SavingsReportScreenState();
}

class _SavingsReportScreenState extends ConsumerState<SavingsReportScreen> {
  DateTime _dateFrom = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _dateTo = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final isBn = Localizations.localeOf(context).languageCode == 'bn';
    final sem = context.semanticColors;
    final colors = context.colors;
    final filter = ReportDateFilter(dateFrom: DateFormatter.api(_dateFrom), dateTo: DateFormatter.api(_dateTo));
    final async = ref.watch(savingsReportProvider(filter));

    return Scaffold(
      appBar: AppBar(title: Text(isBn ? 'সঞ্চয় রিপোর্ট' : 'Savings Report')),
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
              error: (e, _) => AppErrorWidget(error: e, onRetry: () => ref.invalidate(savingsReportProvider(filter))),
              data: (data) {
                final s = Map<String, dynamic>.from(data['summary'] ?? {});
                final areas = List<Map<String, dynamic>>.from((data['area_wise'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)));

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(savingsReportProvider(filter)),
                  child: ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      ReportKpiGrid(items: [
                        ReportKpiItem(
                          label: isBn ? 'মোট জমা' : 'Total Deposits',
                          value: CurrencyFormatter.format((s['total_savings'] ?? 0) as num),
                          color: sem.success,
                          subtitle: '${s['deposit_count'] ?? 0} txns',
                        ),
                        ReportKpiItem(
                          label: isBn ? 'মোট উত্তোলন' : 'Withdrawals',
                          value: CurrencyFormatter.format((s['total_withdraw'] ?? 0) as num),
                          color: sem.danger,
                          subtitle: '${s['withdraw_count'] ?? 0} txns',
                        ),
                        ReportKpiItem(
                          label: isBn ? 'নিট সঞ্চয়' : 'Net Savings',
                          value: CurrencyFormatter.format((s['net_savings'] ?? 0) as num),
                          color: colors.primary,
                        ),
                        ReportKpiItem(
                          label: isBn ? 'মোট স্থিতি' : 'Current Balance',
                          value: CurrencyFormatter.format((s['current_savings_total'] ?? 0) as num),
                          color: sem.info,
                          subtitle: '${s['active_accounts'] ?? 0} ${isBn ? 'সক্রিয় হিসাব' : 'active'}',
                        ),
                      ]),
                      const SizedBox(height: 12),
                      Text(isBn ? 'এলাকা অনুযায়ী সঞ্চয়' : 'Area-wise Breakdown', style: TextStyle(fontWeight: FontWeight.bold, color: colors.onSurface)),
                      const SizedBox(height: 8),
                      if (areas.isEmpty)
                        EmptyState(icon: Icons.savings_outlined, message: isBn ? 'কোনো তথ্য নেই' : 'No area data')
                      else
                        ...areas.map((a) => ReportCompactCard(
                              title: '${a['area_name'] ?? ''} (${a['active_accounts'] ?? 0})',
                              badge: '${a['percentage'] ?? 0}%',
                              metrics: [
                                (label: isBn ? 'জমা' : 'Deposits', value: CurrencyFormatter.format((a['total_deposits'] ?? 0) as num), color: sem.success),
                                (label: isBn ? 'উত্তোলন' : 'Withdraw', value: CurrencyFormatter.format((a['total_withdrawals'] ?? 0) as num), color: sem.danger),
                                (label: isBn ? 'স্থিতি' : 'Balance', value: CurrencyFormatter.format((a['balance'] ?? 0) as num), color: colors.primary),
                              ],
                            )),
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
