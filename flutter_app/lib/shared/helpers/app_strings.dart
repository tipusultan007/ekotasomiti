import 'package:flutter/material.dart';
export '../../l10n/l10n.dart';

/// Legacy compatibility helper; new code should import `l10n/l10n.dart` directly
/// and use `context.l10n` backed by ARB files.
extension AppLocaleCheckExtension on BuildContext {
  bool get isBn => Localizations.localeOf(this).languageCode == 'bn';
}
