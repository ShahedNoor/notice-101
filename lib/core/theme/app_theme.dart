import 'package:material_ui/material_ui.dart';

/// Brand palette from the assessment brief.
abstract final class AppPalette {
  static const Color cyan = Color(0xFF0891B2);
  static const Color mist = Color(0xFFE6F6FA);
  static const Color ink = Color(0xFF0F2530);
  static const Color coral = Color(0xFFE5484D);
}

/// Spacing scale, read from the theme so widgets never hard-code numbers.
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  const AppSpacing({
    this.xs = 4,
    this.sm = 8,
    this.md = 12,
    this.lg = 16,
    this.xl = 24,
    this.radius = 14,
  });

  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;
  final double radius;

  @override
  AppSpacing copyWith({
    double? xs,
    double? sm,
    double? md,
    double? lg,
    double? xl,
    double? radius,
  }) {
    return AppSpacing(
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      radius: radius ?? this.radius,
    );
  }

  @override
  AppSpacing lerp(AppSpacing? other, double t) => other ?? this;
}

/// Opacity used to make read notices "fade back".
@immutable
class NoticeStyle extends ThemeExtension<NoticeStyle> {
  const NoticeStyle({required this.readOpacity, required this.skeletonColor});

  final double readOpacity;
  final Color skeletonColor;

  @override
  NoticeStyle copyWith({double? readOpacity, Color? skeletonColor}) {
    return NoticeStyle(
      readOpacity: readOpacity ?? this.readOpacity,
      skeletonColor: skeletonColor ?? this.skeletonColor,
    );
  }

  @override
  NoticeStyle lerp(NoticeStyle? other, double t) {
    if (other == null) return this;
    return NoticeStyle(
      readOpacity: readOpacity + (other.readOpacity - readOpacity) * t,
      skeletonColor: Color.lerp(skeletonColor, other.skeletonColor, t)!,
    );
  }
}

extension ThemeX on BuildContext {
  ThemeData get theme => Theme.of(this);
  AppSpacing get spacing => Theme.of(this).extension<AppSpacing>()!;
  NoticeStyle get noticeStyle => Theme.of(this).extension<NoticeStyle>()!;
}

abstract final class AppTheme {
  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppPalette.cyan,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppPalette.cyan,
          onPrimary: Colors.white,
          primaryContainer: AppPalette.mist,
          onPrimaryContainer: AppPalette.ink,
          error: AppPalette.coral,
          onSurface: AppPalette.ink,
          surface: Colors.white,
        );
    return _build(
      scheme,
      const NoticeStyle(readOpacity: 0.55, skeletonColor: Color(0xFFE3EBEE)),
    );
  }

  static ThemeData dark() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppPalette.cyan,
          brightness: Brightness.dark,
        ).copyWith(
          primary: const Color(0xFF38BDD8),
          onPrimary: AppPalette.ink,
          primaryContainer: const Color(0xFF13414F),
          onPrimaryContainer: AppPalette.mist,
          error: AppPalette.coral,
          surface: AppPalette.ink,
          onSurface: AppPalette.mist,
        );
    return _build(
      scheme,
      const NoticeStyle(readOpacity: 0.5, skeletonColor: Color(0xFF1E3A47)),
    );
  }

  static ThemeData _build(ColorScheme scheme, NoticeStyle noticeStyle) {
    const spacing = AppSpacing();
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [spacing, noticeStyle],
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.radius),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        showCheckmark: false,
        selectedColor: scheme.primary,
        secondarySelectedColor: scheme.primary,
        labelStyle: TextStyle(color: scheme.onSurface),
        secondaryLabelStyle: TextStyle(color: scheme.onPrimary),
        shape: const StadiumBorder(),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppPalette.ink,
        contentTextStyle: const TextStyle(color: Colors.white),
        actionTextColor: const Color(0xFFF5B14C),
      ),
    );
  }
}
