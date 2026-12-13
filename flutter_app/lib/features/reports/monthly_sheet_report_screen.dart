import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/helpers/currency_formatter.dart';
import '../../shared/widgets/app_error_widget.dart';
import '../../shared/widgets/app_loading_indicator.dart';
import '../../shared/widgets/empty_state.dart';
import 'reports_provider.dart';
import 'widgets/report_compact_widgets.dart';

class MonthlySheetReportScreen extends ConsumerStatefulWidget {
  const MonthlySheetReportScreen({super.key});

  @override
  ConsumerState<MonthlySheetReportScreen> createState() => _MonthlySheetReportScreenState();
}

class _MonthlySheetReportScreenState extends ConsumerState<MonthlySheetReportScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month, 1);
  String _type = 'savings';
  String _frequency = 'daily';

  String get _monthParam => DateFormat('yyyy-MM').format(_month);
  String get _providerKey => '$_monthParam|$_type|$_frequency';

  void _shiftMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta, 1);
    });
  }

  void _showDayCalendarSheet(BuildContext context, Map<String, dynamic> row, int daysInMonth) {
    final isBn = Localizations.localeOf(context).languageCode == 'bn';
    final colors = context.colors;
    final sem = context.semanticColors;
    final days = Map<String, dynamic>.from(row['days'] as Map? ?? {});

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(color: sem.borderSubtle, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text((row['member_name'] ?? '').toString(), style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: colors.onSurface)),
                        Text('${row['account_no'] ?? ''} • ${DateFormat('MMMM yyyy').format(_month)}', style: TextStyle(fontSize: 12, color: sem.textMuted)),
                      ],
                    ),
                  ),
                  Text(
                    CurrencyFormatter.format((row['row_total'] ?? 0) as num),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: sem.success),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: daysInMonth,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  childAspectRatio: 0.95,
                ),
                itemBuilder: (_, idx) {
                  final day = idx + 1;
                  final amt = (days['$day'] ?? 0) as num;
                  final paid = amt > 0;
                  return Container(
                    decoration: BoxDecoration(
                      color: paid ? sem.successContainer : sem.surfaceSubtle,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: paid ? sem.success.withValues(alpha: 0.4) : sem.borderSubtle),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('$day', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: paid ? sem.success : sem.textMuted)),
                        if (paid)
                          Text(
                            '৳${amt.toStringAsFixed(0)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w600, color: sem.success),
                          )
                        else
                          Text('—', style: TextStyle(fontSize: 9, color: sem.textMuted)),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              Text(
                isBn ? '${row['days_paid'] ?? 0} / $daysInMonth দিন আদায় হয়েছে' : '${row['days_paid'] ?? 0} / $daysInMonth days paid',
                style: TextStyle(fontSize: 12, color: sem.textMuted, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBn = Localizations.localeOf(context).languageCode == 'bn';
    final colors = context.colors;
    final sem = context.semanticColors;
    final async = ref.watch(sheetReportProvider(_providerKey));

    return Scaffold(
      appBar: AppBar(
        title: Text(isBn ? 'মাসিক কালেকশন শিট' : 'Monthly Sheet'),
        actions: [
          async.maybeWhen(
            data: (data) => IconButton(
              icon: const Icon(Icons.share_rounded),
              tooltip: isBn ? 'শেয়ার করুন' : 'Share Summary',
              onPressed: () {
                final rows = List<Map<String, dynamic>>.from((data['rows'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)));
                final lines = [
                  'Ekota Somiti — Monthly Sheet ($_monthParam | $_type | $_frequency)',
                  'Accounts: ${data['account_count'] ?? 0} | Total: ${CurrencyFormatter.format((data['grand_total'] ?? 0) as num)}',
                  '',
                  ...rows.take(30).map((r) => '${r['account_no']} ${r['member_name']}: ${CurrencyFormatter.format((r['row_total'] ?? 0) as num)} (${r['days_paid']}/${data['days_in_month']}d)'),
                ];
                SharePlus.instance.share(ShareParams(text: lines.join('\n')));
              },
            ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: colors.surface,
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left_rounded),
                      onPressed: () => _shiftMonth(-1),
                      visualDensity: VisualDensity.compact,
                    ),
                    Text(
                      DateFormat('MMMM yyyy').format(_month),
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: colors.onSurface),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right_rounded),
                      onPressed: () => _shiftMonth(1),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final t in [('savings', isBn ? 'সঞ্চয়' : 'Savings'), ('loan', isBn ? 'ঋণ' : 'Loans')]) ...[
                        ChoiceChip(
                          label: Text(t.$2, style: TextStyle(fontSize: 11, color: _type == t.$1 ? colors.onPrimary : colors.onSurface)),
                          selected: _type == t.$1,
                          selectedColor: colors.primary,
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) => setState(() => _type = t.$1),
                        ),
                        const SizedBox(width: 6),
                      ],
                      const SizedBox(width: 6),
                      for (final f in [
                        ('daily', isBn ? 'দৈনিক' : 'Daily'),
                        ('weekly', isBn ? 'সাপ্তাহিক' : 'Weekly'),
                        ('monthly', isBn ? 'মাসিক' : 'Monthly'),
                      ]) ...[
                        ChoiceChip(
                          label: Text(f.$2, style: TextStyle(fontSize: 11, color: _frequency == f.$1 ? colors.onPrimary : colors.onSurface)),
                          selected: _frequency == f.$1,
                          selectedColor: sem.success,
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) => setState(() => _frequency = f.$1),
                        ),
                        const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: async.when(
              loading: () => const AppLoadingIndicator(),
              error: (e, _) => AppErrorWidget(error: e, onRetry: () => ref.invalidate(sheetReportProvider(_providerKey))),
              data: (data) {
                final daysInMonth = (data['days_in_month'] ?? 30) as int;
                final rows = List<Map<String, dynamic>>.from((data['rows'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)));

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(sheetReportProvider(_providerKey)),
                  child: ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      ReportKpiGrid(items: [
                        ReportKpiItem(label: isBn ? 'মোট হিসাব' : 'Accounts', value: '${data['account_count'] ?? 0}', color: colors.primary),
                        ReportKpiItem(label: isBn ? 'মাসিক আদায়' : 'Monthly Total', value: CurrencyFormatter.format((data['grand_total'] ?? 0) as num), color: sem.success),
                      ]),
                      const SizedBox(height: 10),
                      if (rows.isEmpty)
                        EmptyState(icon: Icons.calendar_month_outlined, message: isBn ? 'কোনো হিসাব পাওয়া যায়নি' : 'No accounts found')
                      else
                        ...rows.map((r) => InkWell(
                              onTap: () => _showDayCalendarSheet(context, r, daysInMonth),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: colors.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: sem.borderSubtle),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            (r['member_name'] ?? '').toString(),
                                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: colors.onSurface),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${r['account_no'] ?? ''} • ${r['days_paid'] ?? 0}/$daysInMonth ${isBn ? 'দিন' : 'days'}',
                                            style: TextStyle(fontSize: 11, color: sem.textMuted),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      CurrencyFormatter.format((r['row_total'] ?? 0) as num),
                                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: sem.success),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(Icons.calendar_view_month_rounded, size: 16, color: sem.textMuted),
                                  ],
                                ),
                              ),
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
