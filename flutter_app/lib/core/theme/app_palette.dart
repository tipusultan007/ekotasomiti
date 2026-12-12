import 'package:flutter/material.dart';

/// Adaptive colour palette.
///
/// Each token returns its original (Tailwind-style) colour in light mode and a
/// mirrored shade in dark mode: dark text becomes light text, pale tints become
/// deep tints, accents become slightly lighter. Use `context.palette.<token>`
/// instead of `Color(0xFF...)` literals so screens work in both themes.
///
/// Generated from the colours used across the app; light values are unchanged.
class AppPalette {
  const AppPalette._(this.isDark);

  final bool isDark;

  static const light = AppPalette._(false);
  static const dark = AppPalette._(true);

  Color _c(int light, int dark) => Color(isDark ? dark : light);

  /// Card / sheet background (white in light mode).
  Color get surface => _c(0xFFFFFFFF, 0xFF1E293B);

  Color get slate50 => _c(0xFFF8FAFC, 0xFF0F172A);
  Color get slate100 => _c(0xFFF1F5F9, 0xFF273449);
  Color get slate200 => _c(0xFFE2E8F0, 0xFF334155);
  Color get slate300 => _c(0xFFCBD5E1, 0xFF475569);
  Color get slate400 => _c(0xFF94A3B8, 0xFF64748B);
  Color get slate500 => _c(0xFF64748B, 0xFF94A3B8);
  Color get slate600 => _c(0xFF475569, 0xFFCBD5E1);
  Color get slate700 => _c(0xFF334155, 0xFFCBD5E1);
  Color get slate800 => _c(0xFF1E293B, 0xFFE2E8F0);
  Color get slate900 => _c(0xFF0F172A, 0xFFF1F5F9);
  Color get slate950 => _c(0xFF020617, 0xFFF8FAFC);

  Color get grey50 => _c(0xFFFAFAFA, 0xFF1F2937);
  Color get grey100 => _c(0xFFF5F5F5, 0xFF273449);
  Color get grey200 => _c(0xFFEEEEEE, 0xFF374151);
  Color get grey300 => _c(0xFFE0E0E0, 0xFF4B5563);
  Color get grey400 => _c(0xFFBDBDBD, 0xFF6B7280);
  Color get grey500 => _c(0xFF9E9E9E, 0xFF9CA3AF);
  Color get grey600 => _c(0xFF757575, 0xFF9CA3AF);
  Color get grey700 => _c(0xFF616161, 0xFFD1D5DB);
  Color get grey800 => _c(0xFF424242, 0xFFE5E7EB);
  Color get grey900 => _c(0xFF212121, 0xFFF3F4F6);

  Color get blue50 => _c(0xFFEFF6FF, 0xFF172554);
  Color get blue100 => _c(0xFFDBEAFE, 0xFF1E3A8A);
  Color get blue200 => _c(0xFFBFDBFE, 0xFF1E40AF);
  Color get blue300 => _c(0xFF93C5FD, 0xFF1D4ED8);
  Color get blue400 => _c(0xFF60A5FA, 0xFF60A5FA);
  Color get blue500 => _c(0xFF3B82F6, 0xFF60A5FA);
  Color get blue600 => _c(0xFF2563EB, 0xFF3B82F6);
  Color get blue700 => _c(0xFF1D4ED8, 0xFF93C5FD);
  Color get blue800 => _c(0xFF1E40AF, 0xFFBFDBFE);
  Color get blue900 => _c(0xFF1E3A8A, 0xFFDBEAFE);
  Color get blue950 => _c(0xFF172554, 0xFFEFF6FF);

  Color get emerald50 => _c(0xFFECFDF5, 0xFF022C22);
  Color get emerald100 => _c(0xFFD1FAE5, 0xFF064E3B);
  Color get emerald200 => _c(0xFFA7F3D0, 0xFF065F46);
  Color get emerald300 => _c(0xFF6EE7B7, 0xFF047857);
  Color get emerald400 => _c(0xFF34D399, 0xFF34D399);
  Color get emerald500 => _c(0xFF10B981, 0xFF34D399);
  Color get emerald600 => _c(0xFF059669, 0xFF10B981);
  Color get emerald700 => _c(0xFF047857, 0xFF6EE7B7);
  Color get emerald800 => _c(0xFF065F46, 0xFFA7F3D0);
  Color get emerald900 => _c(0xFF064E3B, 0xFFD1FAE5);
  Color get emerald950 => _c(0xFF022C22, 0xFFECFDF5);

  Color get green50 => _c(0xFFF0FDF4, 0xFF052E16);
  Color get green100 => _c(0xFFDCFCE7, 0xFF14532D);
  Color get green200 => _c(0xFFBBF7D0, 0xFF166534);
  Color get green300 => _c(0xFF86EFAC, 0xFF15803D);
  Color get green400 => _c(0xFF4ADE80, 0xFF4ADE80);
  Color get green500 => _c(0xFF22C55E, 0xFF4ADE80);
  Color get green600 => _c(0xFF16A34A, 0xFF22C55E);
  Color get green700 => _c(0xFF15803D, 0xFF86EFAC);
  Color get green800 => _c(0xFF166534, 0xFFBBF7D0);
  Color get green900 => _c(0xFF14532D, 0xFFDCFCE7);
  Color get green950 => _c(0xFF052E16, 0xFFF0FDF4);

  Color get teal50 => _c(0xFFF0FDFA, 0xFF042F2E);
  Color get teal100 => _c(0xFFCCFBF1, 0xFF134E4A);
  Color get teal200 => _c(0xFF99F6E4, 0xFF115E59);
  Color get teal300 => _c(0xFF5EEAD4, 0xFF0F766E);
  Color get teal400 => _c(0xFF2DD4BF, 0xFF2DD4BF);
  Color get teal500 => _c(0xFF14B8A6, 0xFF2DD4BF);
  Color get teal600 => _c(0xFF0D9488, 0xFF14B8A6);
  Color get teal700 => _c(0xFF0F766E, 0xFF5EEAD4);
  Color get teal800 => _c(0xFF115E59, 0xFF99F6E4);
  Color get teal900 => _c(0xFF134E4A, 0xFFCCFBF1);
  Color get teal950 => _c(0xFF042F2E, 0xFFF0FDFA);

  Color get red50 => _c(0xFFFEF2F2, 0xFF450A0A);
  Color get red100 => _c(0xFFFEE2E2, 0xFF7F1D1D);
  Color get red200 => _c(0xFFFECACA, 0xFF991B1B);
  Color get red300 => _c(0xFFFCA5A5, 0xFFB91C1C);
  Color get red400 => _c(0xFFF87171, 0xFFF87171);
  Color get red500 => _c(0xFFEF4444, 0xFFF87171);
  Color get red600 => _c(0xFFDC2626, 0xFFEF4444);
  Color get red700 => _c(0xFFB91C1C, 0xFFFCA5A5);
  Color get red800 => _c(0xFF991B1B, 0xFFFECACA);
  Color get red900 => _c(0xFF7F1D1D, 0xFFFEE2E2);
  Color get red950 => _c(0xFF450A0A, 0xFFFEF2F2);

  Color get amber50 => _c(0xFFFFFBEB, 0xFF451A03);
  Color get amber100 => _c(0xFFFEF3C7, 0xFF78350F);
  Color get amber200 => _c(0xFFFDE68A, 0xFF92400E);
  Color get amber300 => _c(0xFFFCD34D, 0xFFB45309);
  Color get amber400 => _c(0xFFFBBF24, 0xFFFBBF24);
  Color get amber500 => _c(0xFFF59E0B, 0xFFFBBF24);
  Color get amber600 => _c(0xFFD97706, 0xFFF59E0B);
  Color get amber700 => _c(0xFFB45309, 0xFFFCD34D);
  Color get amber800 => _c(0xFF92400E, 0xFFFDE68A);
  Color get amber900 => _c(0xFF78350F, 0xFFFEF3C7);
  Color get amber950 => _c(0xFF451A03, 0xFFFFFBEB);

  Color get orange50 => _c(0xFFFFF7ED, 0xFF431407);
  Color get orange100 => _c(0xFFFFEDD5, 0xFF7C2D12);
  Color get orange200 => _c(0xFFFED7AA, 0xFF9A3412);
  Color get orange300 => _c(0xFFFDBA74, 0xFFC2410C);
  Color get orange400 => _c(0xFFFB923C, 0xFFFB923C);
  Color get orange500 => _c(0xFFF97316, 0xFFFB923C);
  Color get orange600 => _c(0xFFEA580C, 0xFFF97316);
  Color get orange700 => _c(0xFFC2410C, 0xFFFDBA74);
  Color get orange800 => _c(0xFF9A3412, 0xFFFED7AA);
  Color get orange900 => _c(0xFF7C2D12, 0xFFFFEDD5);
  Color get orange950 => _c(0xFF431407, 0xFFFFF7ED);

  Color get violet50 => _c(0xFFF5F3FF, 0xFF2E1065);
  Color get violet100 => _c(0xFFEDE9FE, 0xFF4C1D95);
  Color get violet200 => _c(0xFFDDD6FE, 0xFF5B21B6);
  Color get violet300 => _c(0xFFC4B5FD, 0xFF6D28D9);
  Color get violet400 => _c(0xFFA78BFA, 0xFFA78BFA);
  Color get violet500 => _c(0xFF8B5CF6, 0xFFA78BFA);
  Color get violet600 => _c(0xFF7C3AED, 0xFF8B5CF6);
  Color get violet700 => _c(0xFF6D28D9, 0xFFC4B5FD);
  Color get violet800 => _c(0xFF5B21B6, 0xFFDDD6FE);
  Color get violet900 => _c(0xFF4C1D95, 0xFFEDE9FE);
  Color get violet950 => _c(0xFF2E1065, 0xFFF5F3FF);

  Color get purple50 => _c(0xFFFAF5FF, 0xFF3B0764);
  Color get purple100 => _c(0xFFF3E8FF, 0xFF581C87);
  Color get purple200 => _c(0xFFE9D5FF, 0xFF6B21A8);
  Color get purple300 => _c(0xFFD8B4FE, 0xFF7E22CE);
  Color get purple400 => _c(0xFFC084FC, 0xFFC084FC);
  Color get purple500 => _c(0xFFA855F7, 0xFFC084FC);
  Color get purple600 => _c(0xFF9333EA, 0xFFA855F7);
  Color get purple700 => _c(0xFF7E22CE, 0xFFD8B4FE);
  Color get purple800 => _c(0xFF6B21A8, 0xFFE9D5FF);
  Color get purple900 => _c(0xFF581C87, 0xFFF3E8FF);
  Color get purple950 => _c(0xFF3B0764, 0xFFFAF5FF);

  Color get indigo50 => _c(0xFFEEF2FF, 0xFF1E1B4B);
  Color get indigo100 => _c(0xFFE0E7FF, 0xFF312E81);
  Color get indigo200 => _c(0xFFC7D2FE, 0xFF3730A3);
  Color get indigo300 => _c(0xFFA5B4FC, 0xFF4338CA);
  Color get indigo400 => _c(0xFF818CF8, 0xFF818CF8);
  Color get indigo500 => _c(0xFF6366F1, 0xFF818CF8);
  Color get indigo600 => _c(0xFF4F46E5, 0xFF6366F1);
  Color get indigo700 => _c(0xFF4338CA, 0xFFA5B4FC);
  Color get indigo800 => _c(0xFF3730A3, 0xFFC7D2FE);
  Color get indigo900 => _c(0xFF312E81, 0xFFE0E7FF);
  Color get indigo950 => _c(0xFF1E1B4B, 0xFFEEF2FF);

  Color get sky50 => _c(0xFFF0F9FF, 0xFF082F49);
  Color get sky100 => _c(0xFFE0F2FE, 0xFF0C4A6E);
  Color get sky200 => _c(0xFFBAE6FD, 0xFF075985);
  Color get sky300 => _c(0xFF7DD3FC, 0xFF0369A1);
  Color get sky400 => _c(0xFF38BDF8, 0xFF38BDF8);
  Color get sky500 => _c(0xFF0EA5E9, 0xFF38BDF8);
  Color get sky600 => _c(0xFF0284C7, 0xFF0EA5E9);
  Color get sky700 => _c(0xFF0369A1, 0xFF7DD3FC);
  Color get sky800 => _c(0xFF075985, 0xFFBAE6FD);
  Color get sky900 => _c(0xFF0C4A6E, 0xFFE0F2FE);
  Color get sky950 => _c(0xFF082F49, 0xFFF0F9FF);
}

extension AppPaletteContextX on BuildContext {
  AppPalette get palette =>
      Theme.of(this).brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;
}
