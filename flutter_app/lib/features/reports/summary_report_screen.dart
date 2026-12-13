import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/helpers/currency_formatter.dart';
import '../../shared/helpers/date_formatter.dart';
import '../../shared/widgets/app_error_widget.dart';
import '../../shared/widgets/app_loading_indicator.dart';
import 'reports_provider.dart';
import 'widgets/report_compact_widgets.dart';

class SummaryReportScreen extends ConsumerStatefulWidget {
  const SummaryReportScreen({super.key});

  @override
  ConsumerState<SummaryReportScreen> createState() => _SummaryReportScreenState();
}

class _SummaryReportScreenState extends ConsumerState<SummaryReportScreen> {
  DateTime _dateFrom = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime _dateTo = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final isBn = Localizations.localeOf(context).languageCode == 'bn';
    final sem = context.semanticColors;
    final colors = context.colors;
    final filter = ReportDateFilter(dateFrom: DateFormatter.api(_dateFrom), dateTo: DateFormatter.api(_dateTo));
    final async = ref.watch(summaryReportProvider(filter));

    return Scaffold(
      appBar: AppBar(title: Text(isBn ? 'আর্থিক সারসংক্ষেপ' : 'Financial Summary')),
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
              error: (e, _) => AppErrorWidget(error: e, onRetry: () => ref.invalidate(summaryReportProvider(filter))),
              data: (data) {
                final s = Map<String, dynamic>.from(data['summary'] ?? {});
                final programs = List<Map<String, dynamic>>.from((data['savings_by_program'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)));
                final products = List<Map<String, dynamic>>.from((data['loan_by_product'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)));

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(summaryReportProvider(filter)),
                  child: ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      ReportKpiGrid(items: [
                        ReportKpiItem(
                          label: isBn ? 'সঞ্চয় আদায়' : 'Savings In',
                          value: CurrencyFormatter.format((s['savings_collection'] ?? 0) as num),
                          color: sem.success,
                        ),
                        ReportKpiItem(
                          label: isBn ? 'সঞ্চয় উত্তোলন' : 'Withdrawn',
                          value: CurrencyFormatter.format((s['savings_withdrawn'] ?? 0) as num),
                          color: sem.danger,
                        ),
                        ReportKpiItem(
                          label: isBn ? 'ঋণ বিতরণ' : 'Loan Given',
                          value: CurrencyFormatter.format((s['loan_provided'] ?? 0) as num),
                          color: colors.primary,
                        ),
                        ReportKpiItem(
                          label: isBn ? 'ঋণ আদায়' : 'Loan Repaid',
                          value: CurrencyFormatter.format((s['loan_paid'] ?? 0) as num),
                          color: sem.info,
                        ),
                      ]),
                      const SizedBox(height: 12),
                      ReportCompactCard(
                        title: isBn ? 'সামগ্রিক স্থিতি' : 'Portfolio Position',
                        metrics: [
                          (
                            label: isBn ? 'নিট সঞ্চয়' : 'Net Savings',
                            value: CurrencyFormatter.format((s['net_savings'] ?? 0) as num),
                            color: sem.success,
                          ),
                          (
                            label: isBn ? 'মোট সঞ্চয় স্থিতি' : 'Total Savings',
                            value: CurrencyFormatter.format((s['savings_balance'] ?? 0) as num),
                            color: colors.primary,
                          ),
                          (
                            label: isBn ? 'বকেয়া ঋণ' : 'Loan Remain',
                            value: CurrencyFormatter.format((s['loan_remain'] ?? 0) as num),
                            color: sem.warning,
                          ),
                        ],
                      ),
                      if (programs.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(isBn ? 'প্রোগ্রাম অনুযায়ী সঞ্চয়' : 'Savings by Program', style: TextStyle(fontWeight: FontWeight.bold, color: colors.onSurface)),
                        ),
                        ...programs.map((p) => ReportCompactCard(
                              title: (p['name'] ?? '').toString(),
                              metrics: [
                                (label: isBn ? 'আদায়' : 'Collected', value: CurrencyFormatter.format((p['collected'] ?? 0) as num), color: sem.success),
                                (label: isBn ? 'উত্তোলন' : 'Withdrawn', value: CurrencyFormatter.format((p['withdrawn'] ?? 0) as num), color: sem.danger),
                              ],
                            )),
                      ],
                      if (products.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(isBn ? 'প্রোডাক্ট অনুযায়ী ঋণ' : 'Loans by Product', style: TextStyle(fontWeight: FontWeight.bold, color: colors.onSurface)),
                        ),
                        ...products.map((p) => ReportCompactCard(
                              title: (p['name'] ?? '').toString(),
                              metrics: [
                                (label: isBn ? 'বিতরণ' : 'Provided', value: CurrencyFormatter.format((p['provided'] ?? 0) as num), color: colors.primary),
                                (label: isBn ? 'আদায়' : 'Repaid', value: CurrencyFormatter.format((p['repaid'] ?? 0) as num), color: sem.success),
                              ],
                            )),
                      ],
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
