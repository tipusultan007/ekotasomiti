import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/l10n.dart';

class DashboardWeeklyChart extends StatelessWidget {
  final Map<String, dynamic> data;

  const DashboardWeeklyChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final labels = List<String>.from(data['week_labels'] ?? []);
    final savings = List<num>.from(data['week_savings'] ?? []).map((e) => e.toDouble()).toList();
    final loans = List<num>.from(data['week_loans'] ?? []).map((e) => e.toDouble()).toList();

    if (labels.isEmpty) return const SizedBox();

    final colors = context.colors;
    final sem = context.semanticColors;
    final l10n = context.l10n;
    final maxVal = [...savings, ...loans].fold<double>(0, (a, b) => a > b ? a : b);

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: sem.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.bar_chart_rounded, size: 18, color: colors.primary),
                  const SizedBox(width: 6),
                  Text(
                    l10n.weeklyTrend,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: colors.onSurface),
                  ),
                ],
              ),
              Row(
                children: [
                  _buildLegendItem(context, l10n.savings, colors.primary),
                  const SizedBox(width: 10),
                  _buildLegendItem(context, l10n.navLoans, sem.success),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(labels.length, (i) {
                final savingsH = (maxVal > 0 ? (savings[i] / maxVal) * 90 : 0.0).clamp(4.0, 90.0);
                final loansH = (maxVal > 0 ? (loans[i] / maxVal) * 90 : 0.0).clamp(4.0, 90.0);

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            width: 8,
                            height: savingsH,
                            decoration: BoxDecoration(
                              color: colors.primary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 3),
                          Container(
                            width: 8,
                            height: loansH,
                            decoration: BoxDecoration(
                              color: sem.success,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        labels[i],
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: sem.textMuted),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(BuildContext context, String label, Color color) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11, color: context.semanticColors.textMuted, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
