import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/helpers/currency_formatter.dart';
import '../../shared/widgets/app_error_widget.dart';
import '../../shared/widgets/app_loading_indicator.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/status_badge.dart';
import 'reports_provider.dart';
import 'widgets/report_compact_widgets.dart';

class MembersReportScreen extends ConsumerStatefulWidget {
  const MembersReportScreen({super.key});

  @override
  ConsumerState<MembersReportScreen> createState() => _MembersReportScreenState();
}

class _MembersReportScreenState extends ConsumerState<MembersReportScreen> {
  String _status = '';
  String _search = '';
  int _page = 1;
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isBn = Localizations.localeOf(context).languageCode == 'bn';
    final colors = context.colors;
    final sem = context.semanticColors;
    final key = '$_status|$_search|$_page';
    final async = ref.watch(membersReportProvider(key));

    return Scaffold(
      appBar: AppBar(title: Text(isBn ? 'সদস্য রিপোর্ট' : 'Members Report')),
      body: Column(
        children: [
          Container(
            color: colors.surface,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: isBn ? 'নাম, সদস্য নং বা ফোন...' : 'Name, member no or phone...',
                    prefixIcon: const Icon(Icons.search, size: 18),
                    suffixIcon: _search.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {
                                _search = '';
                                _page = 1;
                              });
                            },
                          )
                        : null,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                  ),
                  onSubmitted: (v) => setState(() {
                    _search = v.trim();
                    _page = 1;
                  }),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final opt in [
                        ('', isBn ? 'সকল' : 'All'),
                        ('active', isBn ? 'সক্রিয়' : 'Active'),
                        ('inactive', isBn ? 'নিষ্ক্রিয়' : 'Inactive'),
                        ('closed', isBn ? 'বন্ধ' : 'Closed'),
                      ]) ...[
                        ChoiceChip(
                          label: Text(opt.$2, style: TextStyle(fontSize: 11, color: _status == opt.$1 ? colors.onPrimary : colors.onSurface)),
                          selected: _status == opt.$1,
                          selectedColor: colors.primary,
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) => setState(() {
                            _status = opt.$1;
                            _page = 1;
                          }),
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
              error: (e, _) => AppErrorWidget(error: e, onRetry: () => ref.invalidate(membersReportProvider(key))),
              data: (data) {
                final s = Map<String, dynamic>.from(data['summary'] ?? {});
                final members = List<Map<String, dynamic>>.from((data['members'] as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)));
                final meta = Map<String, dynamic>.from(data['meta'] ?? {});
                final currentPage = (meta['current_page'] ?? 1) as int;
                final lastPage = (meta['last_page'] ?? 1) as int;

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(membersReportProvider(key)),
                  child: ListView(
                    padding: const EdgeInsets.all(12),
                    children: [
                      ReportKpiGrid(items: [
                        ReportKpiItem(label: isBn ? 'মোট সদস্য' : 'Total Members', value: '${s['total_members'] ?? 0}', color: colors.primary),
                        ReportKpiItem(label: isBn ? 'সক্রিয় সদস্য' : 'Active Members', value: '${s['active_members'] ?? 0}', color: sem.success),
                      ]),
                      const SizedBox(height: 10),
                      if (members.isEmpty)
                        EmptyState(icon: Icons.people_outline, message: isBn ? 'কোনো সদস্য পাওয়া যায়নি' : 'No members found')
                      else
                        ...members.map((m) => Container(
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
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                (m['name'] ?? '').toString(),
                                                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: colors.onSurface),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            StatusBadge(status: (m['status'] ?? 'active').toString(), isSmall: true),
                                          ],
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${m['account_numbers'] ?? ''} • ${m['area_name'] ?? ''}${(m['mobile'] ?? '').toString().isNotEmpty ? ' • ${m['mobile']}' : ''}',
                                          style: TextStyle(fontSize: 11, color: sem.textMuted),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(isBn ? 'সঞ্চয়' : 'Savings', style: TextStyle(fontSize: 10, color: sem.textMuted)),
                                      Text(
                                        CurrencyFormatter.format((m['total_savings'] ?? 0) as num),
                                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: sem.success),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            )),
                      if (lastPage > 1)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TextButton(
                              onPressed: currentPage > 1 ? () => setState(() => _page = currentPage - 1) : null,
                              child: Text(isBn ? 'পূর্ববর্তী' : 'Prev'),
                            ),
                            Text('$currentPage / $lastPage', style: TextStyle(fontSize: 12, color: sem.textMuted)),
                            TextButton(
                              onPressed: currentPage < lastPage ? () => setState(() => _page = currentPage + 1) : null,
                              child: Text(isBn ? 'পরবর্তী' : 'Next'),
                            ),
                          ],
                        ),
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
