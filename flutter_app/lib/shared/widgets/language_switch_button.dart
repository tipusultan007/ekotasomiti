import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../features/settings/locale_provider.dart';
import '../../l10n/l10n.dart';

class LanguageSwitchButton extends ConsumerWidget {
  final bool isCompact;
  const LanguageSwitchButton({super.key, this.isCompact = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeProvider).locale;
    final isBn = currentLocale.languageCode == 'bn';
    final l10n = context.l10n;
    final colors = context.colors;
    final sem = context.semanticColors;

    if (isCompact) {
      return InkWell(
        onTap: () {
          ref.read(localeProvider.notifier).toggle();
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: sem.infoContainer,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.language_rounded, size: 14, color: colors.primary),
              const SizedBox(width: 4),
              Text(
                l10n.langShort,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: colors.primary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: sem.surfaceSubtle,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: sem.borderSubtle),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildPill(
            context,
            ref,
            label: l10n.bangla,
            isSelected: isBn,
            locale: const Locale('bn'),
          ),
          _buildPill(
            context,
            ref,
            label: l10n.english,
            isSelected: !isBn,
            locale: const Locale('en'),
          ),
        ],
      ),
    );
  }

  Widget _buildPill(
    BuildContext context,
    WidgetRef ref, {
    required String label,
    required bool isSelected,
    required Locale locale,
  }) {
    final colors = context.colors;
    final sem = context.semanticColors;

    return GestureDetector(
      onTap: () {
        if (!isSelected) {
          ref.read(localeProvider.notifier).setLocale(locale);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  )
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
            color: isSelected ? colors.onSurface : sem.textMuted,
          ),
        ),
      ),
    );
  }
}
