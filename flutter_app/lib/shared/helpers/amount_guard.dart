import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../l10n/l10n.dart';
import 'currency_formatter.dart';

/// Guards against typing mistakes in collection amounts (e.g. an extra zero).
///
/// Returns `true` when the amount looks normal or the officer confirms it.
/// Only interrupts when [amount] is more than [factor]× the [reference]
/// (expected installment / due), so routine collections stay one-tap.
Future<bool> confirmUnusualAmount(
  BuildContext context, {
  required double amount,
  required double reference,
  bool? isBn,
  double factor = 3,
}) async {
  if (reference <= 0 || amount <= reference * factor) return true;

  final l10n = context.l10n;
  HapticFeedback.mediumImpact();
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 40),
      title: Text(l10n.amountGuardTitle),
      content: Text(
        l10n.amountGuardMessage(
          CurrencyFormatter.simple(amount),
          CurrencyFormatter.simple(reference),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l10n.amountGuardEdit),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(l10n.amountGuardConfirm),
        ),
      ],
    ),
  );
  return ok ?? false;
}
