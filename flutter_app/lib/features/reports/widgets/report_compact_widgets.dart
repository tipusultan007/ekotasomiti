import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/helpers/date_formatter.dart';

class ReportDatePresetBar extends StatelessWidget {
  final DateTime dateFrom;
  final DateTime dateTo;
  final void Function(DateTime from, DateTime to) onChanged;

  const ReportDatePresetBar({
    super.key,
    required this.dateFrom,
    required this.dateTo,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isBn = Localizations.localeOf(context).languageCode == 'bn';
    final colors = context.colors;
    final sem = context.semanticColors;
    final now = DateTime.now();
    final todayStr = DateFormatter.api(now);
    final fromStr = DateFormatter.api(dateFrom);
    final toStr = DateFormatter.api(dateTo);

    final isToday = fromStr == todayStr && toStr == todayStr;
    final is7Days = fromStr == DateFormatter.api(now.subtract(const Duration(days: 7))) && toStr == todayStr;
    final monthStart = DateFormatter.api(DateTime(now.year, now.month, 1));
    final isThisMonth = fromStr == monthStart && toStr == todayStr;

    return Container(
      color: colors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _chip(context, isBn ? 'আজ' : 'Today', isToday, () => onChanged(now, now)),
                const SizedBox(width: 6),
                _chip(
                  context,
                  isBn ? '৭ দিন' : '7 Days',
                  is7Days,
                  () => onChanged(now.subtract(const Duration(days: 7)), now),
                ),
                const SizedBox(width: 6),
                _chip(
                  context,
                  isBn ? 'চলতি মাস' : 'This Month',
                  isThisMonth,
                  () => onChanged(DateTime(now.year, now.month, 1), now),
                ),
                const SizedBox(width: 6),
                ActionChip(
                  avatar: Icon(Icons.date_range_rounded, size: 15, color: colors.primary),
                  label: Text(
                    '${DateFormatter.display(dateFrom)} - ${DateFormatter.display(dateTo)}',
                    style: TextStyle(fontSize: 11, color: colors.onSurface, fontWeight: FontWeight.w600),
                  ),
                  backgroundColor: sem.surfaceSubtle,
                  side: BorderSide(color: sem.borderSubtle),
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  visualDensity: VisualDensity.compact,
                  onPressed: () async {
                    final range = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now().add(const Duration(days: 1)),
                      initialDateRange: DateTimeRange(start: dateFrom, end: dateTo),
                    );
                    if (range != null) {
                      onChanged(range.start, range.end);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String label, bool selected, VoidCallback onTap) {
    final colors = context.colors;
    final sem = context.semanticColors;
    return ChoiceChip(
      label: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: selected ? colors.onPrimary : colors.onSurface)),
      selected: selected,
      selectedColor: colors.primary,
      backgroundColor: sem.surfaceSubtle,
      side: BorderSide(color: selected ? colors.primary : sem.borderSubtle),
      visualDensity: VisualDensity.compact,
      onSelected: (_) => onTap(),
    );
  }
}

class ReportKpiItem {
  final String label;
  final String value;
  final Color color;
  final String? subtitle;

  const ReportKpiItem({
    required this.label,
    required this.value,
    required this.color,
    this.subtitle,
  });
}

class ReportKpiGrid extends StatelessWidget {
  final List<ReportKpiItem> items;

  const ReportKpiGrid({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sem = context.semanticColors;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 2.2,
      ),
      itemBuilder: (_, i) {
        final item = items[i];
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: sem.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: sem.textMuted, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                item.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: item.color),
              ),
              if (item.subtitle != null)
                Text(
                  item.subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10, color: sem.textMuted),
                ),
            ],
          ),
        );
      },
    );
  }
}

class ReportCompactCard extends StatelessWidget {
  final String title;
  final String? badge;
  final Color? badgeColor;
  final List<({String label, String value, Color? color})> metrics;

  const ReportCompactCard({
    super.key,
    required this.title,
    this.badge,
    this.badgeColor,
    required this.metrics,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sem = context.semanticColors;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: sem.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: colors.onSurface),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: (badgeColor ?? colors.primary).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badge!,
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: badgeColor ?? colors.primary),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: metrics
                .map(
                  (m) => Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.label, style: TextStyle(fontSize: 10.5, color: sem.textMuted), maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 1),
                        Text(
                          m.value,
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: m.color ?? colors.onSurface),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
