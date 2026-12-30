import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_color.dart';

/// Thèmes clair et sombre : l'app suit le réglage du téléphone.
class AppTheme {
  AppTheme._();

  static ThemeData light() => _theme(AppColor.clair, Brightness.light);
  static ThemeData dark() => _theme(AppColor.nuit, Brightness.dark);
  static ThemeData theme() => light();

  static ThemeData _theme(AppColor c, Brightness luminosite) {
    final base = ThemeData(brightness: luminosite, useMaterial3: true);
    return base.copyWith(
      extensions: [c],
      scaffoldBackgroundColor: c.fond,
      canvasColor: c.fond,
      colorScheme: base.colorScheme.copyWith(
        primary: c.encre,
        onPrimary: c.surEncre,
        secondary: c.encre,
        surface: c.fond,
        onSurface: c.texte,
        error: c.baisse,
      ),
      appBarTheme: AppBarTheme(
        // Prolonge le panneau de tête de l'écran.
        backgroundColor: AppColor.lagune,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      dividerColor: c.separateur,
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.fond,
        indicatorColor: Colors.transparent,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? c.encre : c.texteFaible, size: 26),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => TextStyle(
            fontSize: 11,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
            color: s.contains(WidgetState.selected) ? c.encre : c.texteFaible,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.fond,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: c.separateur,
      ),
      dialogTheme: DialogThemeData(backgroundColor: c.fond, surfaceTintColor: Colors.transparent),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: c.fond,
        surfaceTintColor: Colors.transparent,
        headerForegroundColor: c.texte,
        dividerColor: c.separateur,
        inputDecorationTheme: InputDecorationThemeData(filled: true, fillColor: c.champ),
      ),
      switchTheme: SwitchThemeData(
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.encre : c.champ),
        thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? c.surEncre : c.texteFaible),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.encre),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.encre,
        selectionColor: c.encre.withValues(alpha: 0.3),
        selectionHandleColor: c.encre,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColor.lagune,
        contentTextStyle: const TextStyle(color: Colors.white, fontSize: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
