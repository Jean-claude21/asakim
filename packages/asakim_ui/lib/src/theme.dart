import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// White paper, one rare colour. Every pair used for text is at least 4.5:1.
abstract final class Tone {
  static const brand = Color(0xFF5A1F45);
  static const brandTint = Color(0xFFF7EFF4);
  static const text = Color(0xFF2B2829);
  static const soft = Color(0xFF6D666A);
  static const paper = Color(0xFFFFFFFF);
  static const muted = Color(0xFFF6F4F5);
  static const hairline = Color(0xFFEDEAEB);
  static const strong = Color(0xFFD6D0D3);
  static const notice = Color(0xFFFFF1E6);
  static const onNotice = Color(0xFF674832);
  static const bad = Color(0xFFB83229);
}

abstract final class Gap {
  static const double side = 20;
  static const double section = 32;
}

abstract final class Type {
  static const _tab = [FontFeature.tabularFigures()];
  static const title = TextStyle(fontSize: 26, height: 1.2, fontWeight: FontWeight.w700, letterSpacing: -.5, color: Tone.text);
  static const heading = TextStyle(fontSize: 18, height: 1.3, fontWeight: FontWeight.w700, letterSpacing: -.2, color: Tone.text);
  static const strong = TextStyle(fontSize: 15, height: 1.4, fontWeight: FontWeight.w600, color: Tone.text);
  static const body = TextStyle(fontSize: 15, height: 1.45, fontWeight: FontWeight.w500, color: Tone.text);
  static const small = TextStyle(fontSize: 13, height: 1.35, fontWeight: FontWeight.w500, color: Tone.soft);
  static const amount = TextStyle(fontSize: 15, height: 1.3, fontWeight: FontWeight.w700, fontFeatures: _tab, color: Tone.text);
  static const big = TextStyle(fontSize: 20, height: 1.3, fontWeight: FontWeight.w700, fontFeatures: _tab, color: Tone.text);
}

/// The money signs Manrope lacks.
const _signs = ['packages/asakim_ui/Signs'];

ThemeData asakimTheme() {
  const scheme = ColorScheme.light(
    primary: Tone.brand,
    secondary: Tone.brand,
    onSurface: Tone.text,
    onSurfaceVariant: Tone.soft,
    error: Tone.bad,
    outline: Tone.strong,
    outlineVariant: Tone.hairline,
    primaryContainer: Tone.brandTint,
    onPrimaryContainer: Tone.brand,
    secondaryContainer: Tone.brandTint,
    onSecondaryContainer: Tone.brand,
    surfaceContainerHigh: Tone.paper,
    surfaceContainerHighest: Tone.muted,
  );
  OutlineInputBorder line(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(6),
    borderSide: BorderSide(color: c, width: w),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Tone.paper,
    fontFamily: 'packages/asakim_ui/Manrope',
    fontFamilyFallback: _signs,
    splashFactory: InkSparkle.splashFactory,
    highlightColor: Tone.muted,
    textTheme: const TextTheme(bodyLarge: Type.body, bodyMedium: Type.body, bodySmall: Type.small, titleLarge: Type.heading)
        .apply(fontFamily: 'packages/asakim_ui/Manrope', fontFamilyFallback: _signs),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: Tone.brand, selectionHandleColor: Tone.brand),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Tone.paper,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: Type.body.copyWith(color: Tone.soft),
      errorStyle: Type.small.copyWith(color: Tone.bad),
      errorMaxLines: 3,
      enabledBorder: line(Tone.strong),
      disabledBorder: line(Tone.hairline),
      focusedBorder: line(Tone.brand, 1.5),
      errorBorder: line(Tone.bad),
      focusedErrorBorder: line(Tone.bad, 1.5),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Tone.text,
      contentTextStyle: TextStyle(fontFamily: 'packages/asakim_ui/Manrope', fontFamilyFallback: _signs, fontSize: 15, fontWeight: FontWeight.w500, color: Tone.paper),
      actionTextColor: Color(0xFFF3C9E1),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(6))),
      insetPadding: EdgeInsets.fromLTRB(16, 0, 16, 12),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Tone.paper,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(12))),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Tone.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(8))),
      titleTextStyle: Type.heading,
      contentTextStyle: Type.body,
    ),
    dividerTheme: const DividerThemeData(color: Tone.hairline, thickness: 1, space: 1),
  );
}

/// The bars of the phone, in the colour of the page.
const phoneBars = SystemUiOverlayStyle(
  statusBarColor: Color(0x00FFFFFF),
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: Tone.paper,
  systemNavigationBarIconBrightness: Brightness.dark,
  systemNavigationBarDividerColor: Tone.paper,
  systemNavigationBarContrastEnforced: false,
  systemStatusBarContrastEnforced: false,
);
