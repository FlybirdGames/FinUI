/*
 * @Author: cubevlmu khfahqp@gmail.com
 * @LastEditors: cubevlmu khfahqp@gmail.com
 * Copyright (c) 2026 by FlybirdGames, Licensed under the MIT License.
 */

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fin_ui/app_colors.dart';

const fuiFontFamilyFallback = <String>['Microsoft YaHei', 'PingFang SC'];

@immutable
class FuiAccent {
  const FuiAccent({
    required this.primary,
    required this.hover,
    required this.pressed,
    required this.soft,
    required this.subtle,
  });

  final Color primary;
  final Color hover;
  final Color pressed;
  final Color soft;
  final Color subtle;

  factory FuiAccent.fromColorScheme(ColorScheme scheme) {
    return FuiAccent(
      primary: scheme.primary,
      hover: scheme.primary.withValues(alpha: 0.88),
      pressed: scheme.primary.withValues(alpha: 0.76),
      soft: scheme.primaryContainer,
      subtle: scheme.secondaryContainer,
    );
  }

  FUIPalette applyTo(FUIPalette palette) {
    return palette.withAccent(
      primary: primary,
      primaryHover: hover,
      primaryPressed: pressed,
      primarySoft: soft,
      primarySubtle: subtle,
    );
  }
}

class FuiDynamicThemeBuilder extends StatelessWidget {
  const FuiDynamicThemeBuilder({
    super.key,
    required this.builder,
    this.lightAccent,
    this.darkAccent,
    this.useSystemAccent = true,
  });

  final Widget Function(
    BuildContext context,
    ThemeData lightTheme,
    ThemeData darkTheme,
  )
  builder;
  final FuiAccent? lightAccent;
  final FuiAccent? darkAccent;
  final bool useSystemAccent;

  @override
  Widget build(BuildContext context) {
    return DynamicColorBuilder(
      builder: (lightScheme, darkScheme) {
        final resolvedLightAccent = useSystemAccent && lightScheme != null
            ? FuiAccent.fromColorScheme(lightScheme)
            : lightAccent;
        final resolvedDarkAccent = useSystemAccent && darkScheme != null
            ? FuiAccent.fromColorScheme(darkScheme)
            : darkAccent;

        return builder(
          context,
          FuiTheme.light(accent: resolvedLightAccent),
          FuiTheme.dark(accent: resolvedDarkAccent),
        );
      },
    );
  }
}

abstract final class FuiTheme {
  const FuiTheme._();

  static const ScrollBehavior scrollBehavior = _FuiScrollBehavior();

  /// Page transition policy extracted from the original GXNU Class Tool.
  ///
  /// The old app used ordinary MaterialPageRoute pushes and controlled the
  /// animation through ThemeData.pageTransitionsTheme. Android used
  /// PredictiveBackPageTransitionsBuilder, which falls back to the short
  /// FadeForwards transition for normal push/pop. iOS and macOS keep the
  /// Cupertino horizontal transition.
  ///
  /// FUI also maps Windows/Linux/Fuchsia to PredictiveBackPageTransitionsBuilder
  /// so desktop preview does not fall back to Flutter's default Zoom Material
  /// transition. That keeps the compact Class Tool feel while developing on PC.
  static const PageTransitionsTheme pageTransitionsTheme = PageTransitionsTheme(
    builders: <TargetPlatform, PageTransitionsBuilder>{
      TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
      TargetPlatform.fuchsia: PredictiveBackPageTransitionsBuilder(),
      TargetPlatform.linux: PredictiveBackPageTransitionsBuilder(),
      TargetPlatform.windows: PredictiveBackPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
    },
  );

  static ThemeData light({FuiAccent? accent}) {
    return build(
      palette: accent?.applyTo(FUIColors.light) ?? FUIColors.light,
      brightness: Brightness.light,
    );
  }

  static ThemeData dark({FuiAccent? accent}) {
    return build(
      palette: accent?.applyTo(FUIColors.dark) ?? FUIColors.dark,
      brightness: Brightness.dark,
    );
  }

  static ThemeData build({
    required FUIPalette palette,
    required Brightness brightness,
  }) {
    final colorScheme = FUIColors.applyTo(
      brightness == Brightness.light
          ? const ColorScheme.light()
          : const ColorScheme.dark(),
      palette,
    );
    final isDark = brightness == Brightness.dark;
    final textTheme = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamilyFallback: fuiFontFamilyFallback,
    ).textTheme;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.background,
      canvasColor: palette.background,
      fontFamilyFallback: fuiFontFamilyFallback,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      extensions: <ThemeExtension<dynamic>>[palette],
      textTheme: textTheme.copyWith(
        bodyLarge: textTheme.bodyLarge?.copyWith(height: 1.35),
        bodyMedium: textTheme.bodyMedium?.copyWith(height: 1.35),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        systemOverlayStyle: overlayStyleFor(brightness),
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: palette.border.withValues(alpha: 0.4)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? palette.surfaceAlt.withValues(alpha: 0.4)
            : palette.surface.withValues(alpha: 0.96),
        labelStyle: TextStyle(color: palette.textSecondary),
        hintStyle: TextStyle(color: palette.textTertiary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.primary, width: 1.6),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          side: BorderSide(color: palette.border),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: false,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
        ),
      ),
      pageTransitionsTheme: pageTransitionsTheme,
    );
  }

  static SystemUiOverlayStyle overlayStyleFor(Brightness brightness) {
    final darkIcons = brightness == Brightness.light;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: darkIcons ? Brightness.dark : Brightness.light,
      statusBarBrightness: darkIcons ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: darkIcons
          ? Brightness.dark
          : Brightness.light,
      systemNavigationBarDividerColor: Colors.transparent,
      systemStatusBarContrastEnforced: false,
      systemNavigationBarContrastEnforced: false,
    );
  }
}

class _FuiScrollBehavior extends MaterialScrollBehavior {
  const _FuiScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}
