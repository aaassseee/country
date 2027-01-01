import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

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
/// styling, and automatic alpha-2 badge fallback on Windows (where OS emoji
/// fonts do not render regional indicator flags).
class CountryFlag extends StatelessWidget {
  /// Creates a [CountryFlag] widget for [country].
  const CountryFlag({
    super.key,
    required this.country,
    this.size = 24,
    this.shape = CountryFlagShape.plain,
    this.borderRadius,
    this.backgroundColor,
    this.border,
    this.forceAlpha2Badge = false,
    this.useAlpha2BadgeOnWindows = true,
    this.textStyle,
    this.semanticLabel,
  });

  /// The country whose flag should be displayed.
  final Country country;

  /// Visual size of the flag glyph or container.
  final double size;

  /// Optional container shape around the flag.
  final CountryFlagShape shape;

  /// Custom border radius when [shape] is [CountryFlagShape.roundedRectangle].
  final BorderRadiusGeometry? borderRadius;

  /// Optional background color for badge or shaped containers.
  final Color? backgroundColor;

  /// Optional border for shaped containers or alpha-2 fallback badges.
  final BoxBorder? border;

  /// Forces rendering a styled ISO alpha-2 code badge instead of the emoji.
  final bool forceAlpha2Badge;

  /// Automatically falls back to an alpha-2 badge on [TargetPlatform.windows],
  /// where emoji flag glyphs are not rendered as flag images.
  final bool useAlpha2BadgeOnWindows;

  /// Custom text style for the emoji or alpha-2 badge label.
  final TextStyle? textStyle;

  /// Overrides the accessibility label announced by screen readers.
  ///
  /// Defaults to the localized country name from [BuildContext].
  final String? semanticLabel;

  bool get _shouldRenderAlpha2Badge =>
      forceAlpha2Badge ||
      (useAlpha2BadgeOnWindows &&
          defaultTargetPlatform == TargetPlatform.windows);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final label = semanticLabel ?? context.localizedCountryName(country);

    Widget child;
    if (_shouldRenderAlpha2Badge) {
      final badgeRadius = shape == CountryFlagShape.circle
          ? null
          : (borderRadius ?? BorderRadius.circular(size * 0.22));
      child = Container(
        width: size * 1.35,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor ?? theme.colorScheme.secondaryContainer,
          border: border ??
              Border.all(
                color: theme.colorScheme.outlineVariant,
                width: 0.75,
              ),
          shape: shape == CountryFlagShape.circle
              ? BoxShape.circle
              : BoxShape.rectangle,
          borderRadius: badgeRadius,
        ),
        child: Text(
          country.alpha2,
          style: textStyle ??
              TextStyle(
                fontSize: size * 0.45,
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
        style: textStyle ?? TextStyle(fontSize: size, height: 1.1),
      );

      child = switch (shape) {
        CountryFlagShape.plain => emoji,
        CountryFlagShape.circle => Container(
            width: size * 1.5,
            height: size * 1.5,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: backgroundColor ?? theme.colorScheme.surfaceContainerLow,
              border: border,
              shape: BoxShape.circle,
            ),
            child: emoji,
          ),
        CountryFlagShape.roundedRectangle => Container(
            padding: EdgeInsets.symmetric(
              horizontal: size * 0.25,
              vertical: size * 0.12,
            ),
            decoration: BoxDecoration(
              color: backgroundColor ?? theme.colorScheme.surfaceContainerLow,
              border: border,
              borderRadius: borderRadius ?? BorderRadius.circular(size * 0.25),
            ),
            child: emoji,
          ),
      };
    }

    return Semantics(
      label: label,
      excludeSemantics: true,
      child: child,
    );
  }
}
