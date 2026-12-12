import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/l10n.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final bool isSmall;

  const StatusBadge({super.key, required this.status, this.isSmall = false});

  @override
  Widget build(BuildContext context) {
    final (color, label) = _getStyle(context);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isSmall ? 6 : 10, vertical: isSmall ? 2 : 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: isSmall ? 10 : 12, fontWeight: FontWeight.w600),
      ),
    );
  }

  (Color, String) _getStyle(BuildContext context) {
    final l10n = context.l10n;
    final sem = context.semanticColors;
    final colors = context.colors;
    final s = status.toLowerCase();

    return switch (s) {
      'paid' || 'completed' => (sem.success, l10n.statusPaid),
      'received' => (sem.success, l10n.statusReceived),
      'approved' => (sem.success, l10n.statusApproved),
      'active' => (sem.success, l10n.statusActive),
      'partial' => (colors.primary, l10n.statusPartial),
      'due' => (sem.warning, l10n.statusDue),
      'overdue' => (sem.danger, l10n.statusOverdue),
      'written_off' => (sem.danger, l10n.statusWrittenOff),
      'pending' => (sem.warning, l10n.statusPending),
      'submitted' => (sem.warning, l10n.statusSubmitted),
      'cancelled' || 'rejected' => (sem.danger, l10n.statusCancelled),
      'inactive' => (sem.textMuted, l10n.statusInactive),
      'closed' => (sem.textMuted, l10n.statusClosed),
      _ => (sem.textMuted, status.toUpperCase()),
    };
  }
}
