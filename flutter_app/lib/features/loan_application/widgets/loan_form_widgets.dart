import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/helpers/date_formatter.dart';
import '../../../l10n/l10n.dart';

class LoanProductTag extends StatelessWidget {
  final IconData icon;
  final String text;

  const LoanProductTag({
    super.key,
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sem = context.semanticColors;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: sem.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: colors.primary),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: colors.onSurface),
          ),
        ],
      ),
    );
  }
}

class LoanDatePickerField extends StatelessWidget {
  final String label;
  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  const LoanDatePickerField({
    super.key,
    required this.label,
    required this.date,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sem = context.semanticColors;

    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime(2020),
          lastDate: DateTime(2035),
        );
        if (picked != null) onChanged(picked);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: sem.surfaceSubtle,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: sem.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(fontSize: 10, color: sem.textMuted)),
            const SizedBox(height: 3),
            Row(
              children: [
                Expanded(
                  child: Text(
                    DateFormatter.display(date),
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: colors.onSurface),
                  ),
                ),
                Icon(Icons.calendar_today_outlined, size: 14, color: sem.textMuted),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class LoanPurposeSection extends StatelessWidget {
  final TextEditingController purposeController;
  final TextEditingController remarksController;
  final InputDecoration Function(String label, String hint) inputDecoration;

  const LoanPurposeSection({
    super.key,
    required this.purposeController,
    required this.remarksController,
    required this.inputDecoration,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final sem = context.semanticColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: sem.borderSubtle),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.notes_outlined, color: colors.primary, size: 18),
              const SizedBox(width: 8),
              Text(
                context.l10n.purposeRemarks,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: colors.onSurface),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: purposeController,
            style: const TextStyle(fontSize: 13),
            decoration: inputDecoration(context.l10n.purposeOfTheLoan, context.l10n.eGGroceryShopLivestockFarming),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: remarksController,
            maxLines: 2,
            style: const TextStyle(fontSize: 13),
            decoration: inputDecoration(context.l10n.additionalRemarksNotes, context.l10n.writeAnySpecialInformationAboutThis),
          ),
        ],
      ),
    );
  }
}
