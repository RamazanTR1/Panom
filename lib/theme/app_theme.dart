import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Her iki temada aynı kalan marka renkleri.
abstract final class AppColors {
  static const primaryNavy = Color(0xFF172554);
  static const navyLight = Color(0xFF1E3A8A);
  static const primaryBlue = Color(0xFF2563EB);
  static const ink = Color(0xFF0F172A);
  static const success = Color(0xFF16A34A);
  static const warning = Color(0xFFF59E0B);
  static const error = Color(0xFFDC2626);
}

/// Açık/koyu temaya göre değişen renkler: `context.colors`.
class PanoColors extends ThemeExtension<PanoColors> {
  const PanoColors({
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textBody,
    required this.textSecondary,
    required this.disabled,
    required this.border,
    required this.divider,
    required this.skeleton,
    required this.softBlue,
    required this.softBlueBorder,
    required this.errorSoft,
    required this.errorBorder,
    required this.strong,
    required this.fill,
  });

  static const light = PanoColors(
    background: Color(0xFFF8FAFC),
    surface: Color(0xFFFFFFFF),
    textPrimary: AppColors.ink,
    textBody: Color(0xFF334155),
    textSecondary: Color(0xFF64748B),
    disabled: Color(0xFF94A3B8),
    border: Color(0xFFE2E8F0),
    divider: Color(0xFFF1F5F9),
    skeleton: Color(0xFFEEF2F6),
    softBlue: Color(0xFFEFF6FF),
    softBlueBorder: Color(0xFFDBEAFE),
    errorSoft: Color(0xFFFEF2F2),
    errorBorder: Color(0xFFFECACA),
    strong: AppColors.primaryNavy,
    fill: AppColors.primaryNavy,
  );

  static const dark = PanoColors(
    background: Color(0xFF0B1120),
    surface: Color(0xFF131C2E),
    textPrimary: Color(0xFFF1F5F9),
    textBody: Color(0xFFCBD5E1),
    textSecondary: Color(0xFF94A3B8),
    disabled: Color(0xFF64748B),
    border: Color(0xFF26334A),
    divider: Color(0xFF1E293B),
    skeleton: Color(0xFF1E293B),
    softBlue: Color(0xFF172A4D),
    softBlueBorder: Color(0xFF27447A),
    errorSoft: Color(0xFF3A1A1F),
    errorBorder: Color(0xFF7F2A31),
    strong: Color(0xFFBFDBFE),
    fill: AppColors.primaryBlue,
  );

  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textBody;
  final Color textSecondary;
  final Color disabled;
  final Color border;
  final Color divider;
  final Color skeleton;
  final Color softBlue;
  final Color softBlueBorder;
  final Color errorSoft;
  final Color errorBorder;

  /// Vurgulu yazı (fiyat, marka adı).
  final Color strong;

  /// Beyaz yazı taşıyan dolgu (seçili çip, avatar).
  final Color fill;

  TextStyle get bodySecondary =>
      TextStyle(fontSize: 14, height: 1.5, color: textSecondary);

  TextStyle get caption => TextStyle(fontSize: 12, color: textSecondary);

  @override
  PanoColors copyWith() => this;

  @override
  PanoColors lerp(PanoColors? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension PanoColorsContext on BuildContext {
  PanoColors get colors => Theme.of(this).extension<PanoColors>()!;
}

/// Renk verilmeyen stiller temanın ana yazı rengini alır.
abstract final class AppText {
  static const display = TextStyle(
    fontSize: 28,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.6,
  );
  static const screenTitle = TextStyle(
    fontSize: 22,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
  );
  static const section = TextStyle(fontSize: 18, fontWeight: FontWeight.w600);
  static const cardTitle = TextStyle(
    fontSize: 16,
    height: 1.35,
    fontWeight: FontWeight.w600,
  );
  static const label = TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
}

ThemeData buildAppTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final c = dark ? PanoColors.dark : PanoColors.light;
  OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  const buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  );
  const buttonText = TextStyle(
    fontFamily: 'Inter',
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    extensions: [c],
    fontFamily: 'Inter',
    scaffoldBackgroundColor: c.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primaryBlue,
      brightness: brightness,
      onSurface: c.textPrimary,
      onSurfaceVariant: c.textSecondary,
      outline: c.border,
      primary: AppColors.primaryBlue,
      error: AppColors.error,
      surface: c.surface,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: c.background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: c.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      systemOverlayStyle: dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      titleTextStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        color: c.textPrimary,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: c.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: TextStyle(fontSize: 15, color: c.disabled),
      prefixIconColor: c.textSecondary,
      suffixIconColor: c.textSecondary,
      enabledBorder: inputBorder(c.border),
      focusedBorder: inputBorder(AppColors.primaryBlue, 2),
      errorBorder: inputBorder(AppColors.error),
      focusedErrorBorder: inputBorder(AppColors.error, 2),
      errorStyle: const TextStyle(fontSize: 12, color: AppColors.error),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        disabledBackgroundColor: c.border,
        disabledForegroundColor: c.disabled,
        minimumSize: const Size(64, 52),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: c.surface,
        foregroundColor: c.textPrimary,
        side: BorderSide(color: c.border),
        minimumSize: const Size(64, 52),
        shape: buttonShape,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primaryBlue,
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: c.softBlue,
      height: 70,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          color: selected ? AppColors.primaryBlue : c.textSecondary,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 22,
          color: states.contains(WidgetState.selected)
              ? AppColors.primaryBlue
              : c.textSecondary,
        ),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: dark ? const Color(0xFF334155) : AppColors.ink,
      contentTextStyle: const TextStyle(
        fontFamily: 'Inter',
        fontSize: 14,
        color: Colors.white,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}
