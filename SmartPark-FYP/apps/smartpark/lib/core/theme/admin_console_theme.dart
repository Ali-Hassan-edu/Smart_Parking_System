import 'package:flutter/material.dart';

/// Console-only palette and input states. The app theme remains the source of
/// the user's light/dark preference.
abstract final class AdminConsoleTheme {
  static const ink = Color(0xFF102535);
  static const rail = Color(0xFF122936);
  static const railText = Color(0xFFC9D8DB);
  static const mint = Color(0xFF9EEBD7);
  static const teal = Color(0xFF006C62);
  static const paper = Color(0xFFF1F5F4);
  static const amber = Color(0xFFF6C77A);
  static const fast = Duration(milliseconds: 150);
  static const reveal = Duration(milliseconds: 240);
  static const easing = Curves.easeOutCubic;

  static Duration motionOf(BuildContext context, [Duration duration = fast]) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;

  static ThemeData apply(ThemeData base, {required bool reduceMotion}) {
    final dark = base.brightness == Brightness.dark;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: teal,
          brightness: base.brightness,
        ).copyWith(
          primary: dark ? mint : teal,
          onPrimary: dark ? ink : Colors.white,
          primaryContainer: dark
              ? const Color(0xFF18443F)
              : const Color(0xFFD8F3EC),
          onPrimaryContainer: dark ? mint : const Color(0xFF0B453F),
          secondaryContainer: dark
              ? const Color(0xFF28423E)
              : const Color(0xFFE0EEEA),
          onSecondaryContainer: dark ? mint : const Color(0xFF194741),
          tertiary: dark ? amber : const Color(0xFF84581A),
          surface: dark ? const Color(0xFF17272E) : const Color(0xFFFCFEFD),
          surfaceContainerLow: dark ? const Color(0xFF1E3037) : paper,
          onSurface: dark ? const Color(0xFFEAF2F1) : ink,
          onSurfaceVariant: dark
              ? const Color(0xFFB7CCC9)
              : const Color(0xFF435B60),
          outlineVariant: dark
              ? const Color(0xFF3A5157)
              : const Color(0xFFD2DFDC),
          surfaceTint: Colors.transparent,
        );
    final typography = base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    final text = typography.copyWith(
      headlineLarge: typography.headlineLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -1.1,
      ),
      headlineMedium: typography.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.75,
      ),
      headlineSmall: typography.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      titleMedium: typography.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.15,
      ),
      bodyMedium: typography.bodyMedium?.copyWith(height: 1.4),
      labelLarge: typography.labelLarge?.copyWith(fontWeight: FontWeight.w700),
    );
    final corner = BorderRadius.circular(10);
    final rounded = RoundedRectangleBorder(borderRadius: corner);
    final duration = reduceMotion ? Duration.zero : fast;
    BorderSide line(Color color, [double width = 1]) =>
        BorderSide(color: color, width: width);
    OutlineInputBorder input(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: corner,
          borderSide: line(color, width),
        );
    bool interactive(Set<WidgetState> states) =>
        states.contains(WidgetState.focused) ||
        states.contains(WidgetState.hovered) ||
        states.contains(WidgetState.pressed);

    ButtonStyle treatment({
      bool solid = false,
      bool outlined = false,
    }) => ButtonStyle(
      animationDuration: duration,
      minimumSize: const WidgetStatePropertyAll(Size(44, 44)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      ),
      textStyle: WidgetStatePropertyAll(text.labelLarge),
      shape: WidgetStatePropertyAll(rounded),
      elevation: const WidgetStatePropertyAll(0),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return scheme.onSurface.withValues(alpha: .44);
        }
        if (solid) return scheme.onPrimary;
        return interactive(states) ? scheme.onPrimaryContainer : scheme.primary;
      }),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return solid
              ? scheme.onSurface.withValues(alpha: .10)
              : Colors.transparent;
        }
        if (solid) {
          return interactive(states)
              ? Color.lerp(scheme.primary, scheme.onPrimary, .12)
              : scheme.primary;
        }
        return interactive(states)
            ? scheme.primaryContainer
            : (outlined ? scheme.surface : Colors.transparent);
      }),
      side: outlined
          ? WidgetStateProperty.resolveWith(
              (states) => line(
                interactive(states) ? scheme.primary : scheme.outlineVariant,
              ),
            )
          : null,
    );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surfaceContainerLow,
      canvasColor: scheme.surfaceContainerLow,
      textTheme: text,
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: scheme.surfaceContainerLow,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: line(scheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(style: treatment(solid: true)),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: treatment(solid: true),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: treatment(outlined: true),
      ),
      textButtonTheme: TextButtonThemeData(style: treatment()),
      iconButtonTheme: IconButtonThemeData(
        style: treatment().copyWith(
          padding: const WidgetStatePropertyAll(EdgeInsets.all(8)),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: rounded,
        side: line(scheme.outlineVariant),
        backgroundColor: scheme.surface,
        selectedColor: scheme.primaryContainer,
        labelStyle: text.labelLarge?.copyWith(color: scheme.onSurface),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surface,
        border: input(scheme.outlineVariant),
        enabledBorder: input(scheme.outlineVariant),
        focusedBorder: input(scheme.primary, 2),
        errorBorder: input(scheme.error),
        focusedErrorBorder: input(scheme.error, 2),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
          (states) => TextStyle(
            color: states.contains(WidgetState.error)
                ? scheme.error
                : scheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
      ),
      listTileTheme: ListTileThemeData(
        selectedColor: scheme.onPrimaryContainer,
        selectedTileColor: scheme.primaryContainer,
        iconColor: scheme.onSurfaceVariant,
        textColor: scheme.onSurface,
        titleTextStyle: text.titleMedium,
        subtitleTextStyle: text.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
          height: 1.35,
        ),
        shape: rounded,
      ),
      dataTableTheme: DataTableThemeData(
        headingTextStyle: text.labelLarge?.copyWith(
          color: scheme.onPrimaryContainer,
        ),
        headingRowColor: WidgetStatePropertyAll(scheme.secondaryContainer),
        dataTextStyle: text.bodyMedium,
        dataRowColor: WidgetStateProperty.resolveWith(
          (states) => interactive(states) ? scheme.primaryContainer : null,
        ),
        dividerThickness: 1,
        headingRowHeight: 46,
        dataRowMinHeight: 48,
        dataRowMaxHeight: 76,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        shape: rounded,
      ),
      bottomSheetTheme: base.bottomSheetTheme.copyWith(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.onSurface,
          borderRadius: BorderRadius.circular(7),
        ),
        textStyle: TextStyle(color: scheme.surface, fontSize: 12),
      ),
    );
  }
}
