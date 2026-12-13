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

class LoansReportScreen extends ConsumerStatefulWidget {
  const LoansReportScreen({super.key});

  @override
  ConsumerState<LoansReportScreen> createState() => _LoansReportScreenState();
}

class _LoansReportScreenState extends ConsumerState<LoansReportScreen> {
  DateTime _dateFrom = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _dateTo = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final isBn = Localizations.localeOf(context).languageCode == 'bn';
    final sem = context.semanticColors;
    final colors = context.colors;
    final filter = ReportDateFilter(dateFrom: DateFormatter.api(_dateFrom), dateTo: DateFormatter.api(_dateTo));
    final async = ref.watch(loansReportProvider(filter));

    return Scaffold(
      appBar: AppBar(title: Text(isBn ? 'ঋণ রিপোর্ট' : 'Loans Report')),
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
              error: (e, _) => AppErrorWidget(error: e, onRetry: () => ref.invalidate(loansReportProvider(filter))),
              data: (data) {
                final s = Map<String, dynamic>.from(data['summary'] ?? {});
                final areas = List<Map<String, dynamic>>.from((data['area_wise'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)));

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(loansReportProvider(filter)),
                  child: ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      ReportKpiGrid(items: [
                        ReportKpiItem(
                          label: isBn ? 'ঋণ বিতরণ' : 'Disbursed',
                          value: CurrencyFormatter.format((s['total_loan_provide'] ?? 0) as num),
                          color: colors.primary,
                          subtitle: '${s['loans_provided_count'] ?? 0} loans',
                        ),
                        ReportKpiItem(
                          label: isBn ? 'ঋণ আদায়' : 'Collected',
                          value: CurrencyFormatter.format((s['loan_collection'] ?? 0) as num),
                          color: sem.success,
                          subtitle: '${isBn ? 'সুদ' : 'Int'}: ${CurrencyFormatter.format((s['interest_earned'] ?? 0) as num)}',
                        ),
                        ReportKpiItem(
                          label: isBn ? 'চলমান স্থিতি' : 'Outstanding',
                          value: CurrencyFormatter.format((s['loan_balance'] ?? 0) as num),
                          color: sem.info,
                          subtitle: '${s['active_loans_count'] ?? 0} active',
                        ),
                        ReportKpiItem(
                          label: isBn ? 'খেলাপি বকেয়া' : 'Overdue',
                          value: CurrencyFormatter.format((s['overdue_amount'] ?? 0) as num),
                          color: sem.danger,
                        ),
                      ]),
                      const SizedBox(height: 12),
                      Text(isBn ? 'এলাকা অনুযায়ী ঋণ' : 'Area-wise Breakdown', style: TextStyle(fontWeight: FontWeight.bold, color: colors.onSurface)),
                      const SizedBox(height: 8),
                      if (areas.isEmpty)
                        EmptyState(icon: Icons.monetization_on_outlined, message: isBn ? 'কোনো তথ্য নেই' : 'No area data')
                      else
                        ...areas.map((a) => ReportCompactCard(
                              title: '${a['area_name'] ?? ''} (${a['active_loans'] ?? 0})',
                              badge: '${a['percentage'] ?? 0}%',
                              metrics: [
                                (label: isBn ? 'আদায়' : 'Collected', value: CurrencyFormatter.format((a['loan_collection'] ?? 0) as num), color: sem.success),
                                (label: isBn ? 'স্থিতি' : 'Balance', value: CurrencyFormatter.format((a['loan_balance'] ?? 0) as num), color: colors.primary),
                                (label: isBn ? 'খেলাপি' : 'Overdue', value: CurrencyFormatter.format((a['overdue'] ?? 0) as num), color: sem.danger),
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
