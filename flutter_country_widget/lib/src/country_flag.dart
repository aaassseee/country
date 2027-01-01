import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_widget_theme.dart';

/// Visual container shapes supported by [CountryFlag].
enum CountryFlagShape {
  /// Renders the flag glyph without an enclosing badge container.
  plain,

  /// Renders the flag inside a circular container.
  circle,

  /// Renders the flag inside a rounded-rectangle container.
  roundedRectangle,
}

/// Displays a country's flag emoji with accessible semantics, optional shaped
/// styling, custom renderer hook, theme inheritance via [CountryWidgetTheme],
/// and automatic alpha-2 badge fallback on Windows.
class CountryFlag extends StatelessWidget {
  /// Creates a [CountryFlag] widget for [country].
  const CountryFlag({
    super.key,
    required this.country,
    this.size,
    this.width,
    this.height,
    this.shape,
    this.padding,
    this.borderRadius,
    this.backgroundColor,
    this.border,
    this.boxShadow,
    this.forceAlpha2Badge,
    this.useAlpha2BadgeOnWindows,
    this.textStyle,
    this.semanticLabel,
    this.includeSemantics = true,
    this.builder,
  });

  /// The country whose flag should be displayed.
  final Country country;

  /// Visual size of the flag glyph or container.
  ///
  /// Defaults to [CountryWidgetTheme.flagSize] or `24`.
  final double? size;

  /// Optional explicit width override for the container.
  final double? width;

  /// Optional explicit height override for the container.
  final double? height;

  /// Optional container shape around the flag.
  ///
  /// Defaults to [CountryWidgetTheme.flagShape] or [CountryFlagShape.plain].
  final CountryFlagShape? shape;

  /// Optional custom inner padding for shaped or badge containers.
  final EdgeInsetsGeometry? padding;

  /// Custom border radius when [shape] is [CountryFlagShape.roundedRectangle].
  final BorderRadiusGeometry? borderRadius;

  /// Optional background color for badge or shaped containers.
  final Color? backgroundColor;

  /// Optional border for shaped containers or alpha-2 fallback badges.
  final BoxBorder? border;

  /// Optional shadows for shaped containers or alpha-2 fallback badges.
  final List<BoxShadow>? boxShadow;

  /// Forces rendering a styled ISO alpha-2 code badge instead of the emoji.
  final bool? forceAlpha2Badge;

  /// Automatically falls back to an alpha-2 badge on [TargetPlatform.windows],
  /// where emoji flag glyphs are not rendered as flag images.
  final bool? useAlpha2BadgeOnWindows;

  /// Custom text style for the emoji or alpha-2 badge label.
  final TextStyle? textStyle;

  /// Overrides the accessibility label announced by screen readers.
  ///
  /// Defaults to the localized country name from [BuildContext].
  final String? semanticLabel;

  /// Whether to wrap the flag in a [Semantics] node.
  ///
  /// Set to `false` when the flag is decorative inside a parent widget that
  /// already exposes the country name (such as [CountryChip]).
  final bool includeSemantics;

  /// Completely custom flag renderer (e.g. SVG or image assets), still wrapped
  /// in accessible [Semantics] when [includeSemantics] is `true`.
  final CountryFlagBuilder? builder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final countryTheme = CountryWidgetTheme.maybeOf(context);
    final effectiveBuilder = builder ?? countryTheme?.flagBuilder;

    Widget wrapSemantics(Widget widget) {
      if (!includeSemantics) {
        return widget;
      }
      final label = semanticLabel ?? context.localizedCountryName(country);
      return Semantics(
        label: label,
        excludeSemantics: true,
        child: widget,
      );
    }

    if (effectiveBuilder != null) {
      return wrapSemantics(effectiveBuilder(context, country));
    }

    final effectiveSize = size ?? countryTheme?.flagSize ?? 24;
    final effectiveShape =
        shape ?? countryTheme?.flagShape ?? CountryFlagShape.plain;
    final effectiveForceAlpha2 =
        forceAlpha2Badge ?? countryTheme?.forceAlpha2Badge ?? false;
    final effectiveWindowsFallback = useAlpha2BadgeOnWindows ??
        countryTheme?.useAlpha2BadgeOnWindows ??
        true;
    final effectiveBackgroundColor =
        backgroundColor ?? countryTheme?.flagBackgroundColor;
    final effectiveBorder = border ?? countryTheme?.flagBorder;
    final effectiveBorderRadius =
        borderRadius ?? countryTheme?.flagBorderRadius;

    final shouldRenderAlpha2Badge = effectiveForceAlpha2 ||
        (effectiveWindowsFallback &&
            defaultTargetPlatform == TargetPlatform.windows);

    Widget child;
    if (shouldRenderAlpha2Badge) {
      final badgeRadius = effectiveShape == CountryFlagShape.circle
          ? null
          : (effectiveBorderRadius ??
              BorderRadius.circular(effectiveSize * 0.22));
      child = Container(
        width: width ?? effectiveSize * 1.35,
        height: height ?? effectiveSize,
        padding: padding,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: effectiveBackgroundColor ??
              theme.colorScheme.secondaryContainer,
          border: effectiveBorder ??
              Border.all(
                color: theme.colorScheme.outlineVariant,
                width: 0.75,
              ),
          boxShadow: boxShadow,
          shape: effectiveShape == CountryFlagShape.circle
              ? BoxShape.circle
              : BoxShape.rectangle,
          borderRadius: badgeRadius,
        ),
        child: Text(
          country.alpha2,
          style: textStyle ??
              TextStyle(
                fontSize: effectiveSize * 0.45,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                color: theme.colorScheme.onSecondaryContainer,
                height: 1.0,
              ),
        ),
      );
    } else {
      final emoji = Text(
        country.flagEmoji,
        style: textStyle ?? TextStyle(fontSize: effectiveSize, height: 1.1),
      );

      child = switch (effectiveShape) {
        CountryFlagShape.plain => (width != null || height != null || padding != null)
            ? Container(
                width: width,
                height: height,
                padding: padding,
                alignment: Alignment.center,
                child: emoji,
              )
            : emoji,
        CountryFlagShape.circle => Container(
            width: width ?? effectiveSize * 1.5,
            height: height ?? effectiveSize * 1.5,
            padding: padding,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: effectiveBackgroundColor ??
                  theme.colorScheme.surfaceContainerLow,
              border: effectiveBorder,
              boxShadow: boxShadow,
              shape: BoxShape.circle,
            ),
            child: emoji,
          ),
        CountryFlagShape.roundedRectangle => Container(
            width: width,
            height: height,
            padding: padding ??
                EdgeInsets.symmetric(
                  horizontal: effectiveSize * 0.25,
                  vertical: effectiveSize * 0.12,
                ),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: effectiveBackgroundColor ??
                  theme.colorScheme.surfaceContainerLow,
              border: effectiveBorder,
              boxShadow: boxShadow,
              borderRadius: effectiveBorderRadius ??
                  BorderRadius.circular(effectiveSize * 0.25),
            ),
            child: emoji,
          ),
      };
    }

    return wrapSemantics(child);
  }
}
