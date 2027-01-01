import 'package:country_flags/country_flags.dart' as cf;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_widget_theme.dart';

/// Visual container shapes supported by [CountryFlag].
enum CountryFlagShape {
  /// Renders the flag in its default rectangular (or plain emoji) appearance.
  plain,

  /// Renders the flag inside a circular clip/container.
  circle,

  /// Renders the flag inside a rounded-rectangle clip/container.
  roundedRectangle,
}

/// Rendering mode used by [CountryFlag].
enum CountryFlagDisplayMode {
  /// Renders a crisp, full-color binary-SVG vector flag that works identically
  /// across Web, Windows, macOS, Linux, Android, and iOS.
  vector,

  /// Renders the platform's native Unicode flag emoji ([Country.flagEmoji]).
  emoji,

  /// Renders native flag emoji on mobile/macOS and automatically uses crisp
  /// vector flags on Web, Windows, and Linux where flag emojis are commonly
  /// missing or unsupported.
  emojiWithVectorFallback,

  /// Renders a styled two-letter ISO 3166-1 alpha-2 badge (e.g. `US`, `HK`).
  alpha2Badge,
}

/// Displays a country's flag with accessible semantics, crisp vector rendering
/// across Web, Desktop, and Mobile, optional shaped styling, custom renderer
/// hook, and theme inheritance via [CountryWidgetTheme].
class CountryFlag extends StatelessWidget {
  /// Creates a [CountryFlag] widget for [country].
  const CountryFlag({
    super.key,
    required this.country,
    this.size,
    this.width,
    this.height,
    this.shape,
    this.displayMode,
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
    this.locale,
    this.builder,
  })  : assert(size == null || size > 0, 'size must be positive'),
        assert(width == null || width >= 0, 'width must be non-negative'),
        assert(height == null || height >= 0, 'height must be non-negative');

  /// The country whose flag should be displayed.
  final Country country;

  /// Visual size (height) of the flag glyph or container.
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

  /// Rendering mode for the flag.
  ///
  /// Defaults to [CountryWidgetTheme.flagDisplayMode] or
  /// [CountryFlagDisplayMode.vector] so flags render reliably on Web, Desktop
  /// (Windows/macOS/Linux), and Mobile.
  final CountryFlagDisplayMode? displayMode;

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

  /// Forces rendering a styled ISO alpha-2 code badge instead of a flag.
  final bool? forceAlpha2Badge;

  /// Legacy option: only consulted when [displayMode] is
  /// [CountryFlagDisplayMode.emoji] (ignored in [CountryFlagDisplayMode.vector]
  /// mode). When `true`, falls back to an alpha-2 badge on
  /// [TargetPlatform.windows].
  final bool? useAlpha2BadgeOnWindows;

  /// Custom text style for emoji or alpha-2 badge labels.
  final TextStyle? textStyle;

  /// Overrides the accessibility label announced by screen readers.
  ///
  /// Defaults to the localized country name resolved with [locale] or
  /// [BuildContext].
  final String? semanticLabel;

  /// Whether to wrap the flag in a [Semantics] node.
  ///
  /// Set to `false` when the flag is decorative inside a parent widget that
  /// already exposes the country name (such as [CountryChip]). When `false`,
  /// inner text/emoji nodes are wrapped in [ExcludeSemantics].
  final bool includeSemantics;

  /// Optional [Locale] override used when resolving the default [semanticLabel].
  final Locale? locale;

  /// Completely custom flag renderer (e.g. custom SVG or image assets), still
  /// wrapped in accessible [Semantics] when [includeSemantics] is `true`.
  final CountryFlagBuilder? builder;

  static final Map<String, bool> _hasVectorFlagCache = <String, bool>{};

  static bool _hasVectorFlag(String alpha2) {
    return _hasVectorFlagCache.putIfAbsent(
      alpha2,
      () => cf.FlagCode.fromCountryCode(alpha2) != null,
    );
  }

  static BoxBorder? _safeCircleBorder(BoxBorder? border) {
    if (border == null || border.isUniform) return border;
    final candidates = <BorderSide>[
      border.top,
      border.bottom,
      if (border is Border) ...[border.left, border.right],
      if (border is BorderDirectional) ...[border.start, border.end],
    ];
    final side = candidates.firstWhere(
      (s) => s != BorderSide.none,
      orElse: () => BorderSide.none,
    );
    return Border.fromBorderSide(side);
  }

  static bool get _platformLacksReliableFlagEmoji =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux;

  Widget _buildAlpha2Badge(
    ThemeData theme,
    double effectiveSize,
    CountryFlagShape effectiveShape,
    Color? effectiveBackgroundColor,
    BoxBorder? effectiveBorder,
    BorderRadiusGeometry? effectiveBorderRadius,
  ) {
    final isCircle = effectiveShape == CountryFlagShape.circle;
    final rawBorder = effectiveBorder ??
        Border.all(
          color: theme.colorScheme.outlineVariant,
          width: 0.75,
        );
    final resolvedBorder = isCircle ? _safeCircleBorder(rawBorder) : rawBorder;
    final canUseBorderRadius = !isCircle && (resolvedBorder?.isUniform ?? true);
    final badgeRadius = canUseBorderRadius
        ? (effectiveBorderRadius ??
            BorderRadius.circular(effectiveSize * 0.22))
        : null;
    return Container(
      width: width ?? (isCircle ? effectiveSize : effectiveSize * 1.35),
      height: height ?? effectiveSize,
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 2),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color:
            effectiveBackgroundColor ?? theme.colorScheme.secondaryContainer,
        border: resolvedBorder,
        boxShadow: boxShadow,
        shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: badgeRadius,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          country.alpha2,
          maxLines: 1,
          softWrap: false,
          style: textStyle ??
              TextStyle(
                fontSize: effectiveSize * 0.45,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
                color: theme.colorScheme.onSecondaryContainer,
                height: 1.0,
              ),
        ),
      ),
    );
  }

  Widget _buildVectorFlag(
    ThemeData theme,
    double effectiveSize,
    CountryFlagShape effectiveShape,
    Color? effectiveBackgroundColor,
    BoxBorder? effectiveBorder,
    BorderRadiusGeometry? effectiveBorderRadius,
  ) {
    if (!_hasVectorFlag(country.alpha2)) {
      return _buildAlpha2Badge(
        theme,
        effectiveSize,
        effectiveShape,
        effectiveBackgroundColor,
        effectiveBorder,
        effectiveBorderRadius,
      );
    }

    final isCircle = effectiveShape == CountryFlagShape.circle;
    final flagWidth =
        width ?? (isCircle ? effectiveSize : effectiveSize * 4 / 3);
    final flagHeight = height ?? effectiveSize;

    final rawFlag = cf.CountryFlag.fromCountryCode(
      country.alpha2,
      theme: cf.ImageTheme(
        width: flagWidth,
        height: flagHeight,
        shape: const cf.Rectangle(),
      ),
    );

    final hasDecoration = effectiveBackgroundColor != null ||
        effectiveBorder != null ||
        boxShadow != null;
    final resolvedBorder =
        isCircle ? _safeCircleBorder(effectiveBorder) : effectiveBorder;

    final BorderRadiusGeometry? clipRadius = switch (effectiveShape) {
      CountryFlagShape.plain =>
        effectiveBorderRadius ?? BorderRadius.circular(2),
      CountryFlagShape.circle => null,
      CountryFlagShape.roundedRectangle =>
        effectiveBorderRadius ?? BorderRadius.circular(effectiveSize * 0.22),
    };

    final decorationRadius = (!isCircle &&
            hasDecoration &&
            (resolvedBorder == null || resolvedBorder.isUniform))
        ? clipRadius
        : null;
    final effectiveClipRadius =
        (!isCircle && hasDecoration && decorationRadius == null)
            ? BorderRadius.zero
            : clipRadius;

    final Widget clipped = isCircle
        ? AspectRatio(
            aspectRatio: 1,
            child: ClipOval(child: rawFlag),
          )
        : (effectiveClipRadius == BorderRadius.zero
            ? rawFlag
            : ClipRRect(
                borderRadius: effectiveClipRadius!,
                child: rawFlag,
              ));

    if (!hasDecoration && padding == null) {
      return SizedBox(
        width: flagWidth,
        height: flagHeight,
        child: isCircle ? Center(child: clipped) : clipped,
      );
    }

    return Container(
      width: flagWidth,
      height: flagHeight,
      padding: padding,
      alignment: Alignment.center,
      decoration: hasDecoration
          ? BoxDecoration(
              color: effectiveBackgroundColor,
              border: resolvedBorder,
              boxShadow: boxShadow,
              shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: decorationRadius,
            )
          : null,
      child: clipped,
    );
  }

  Widget _buildEmojiFlag(
    ThemeData theme,
    double effectiveSize,
    CountryFlagShape effectiveShape,
    Color? effectiveBackgroundColor,
    BoxBorder? effectiveBorder,
    BorderRadiusGeometry? effectiveBorderRadius,
  ) {
    final emoji = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        country.flagEmoji,
        maxLines: 1,
        softWrap: false,
        style: textStyle ?? TextStyle(fontSize: effectiveSize, height: 1.1),
      ),
    );

    final canUseBorderRadius =
        effectiveBorder == null || effectiveBorder.isUniform;

    return switch (effectiveShape) {
      CountryFlagShape.plain => (width != null ||
              height != null ||
              padding != null ||
              effectiveBackgroundColor != null ||
              effectiveBorder != null ||
              boxShadow != null)
          ? Container(
              width: width,
              height: height,
              padding: padding,
              alignment: Alignment.center,
              decoration: (effectiveBackgroundColor != null ||
                      effectiveBorder != null ||
                      boxShadow != null)
                  ? BoxDecoration(
                      color: effectiveBackgroundColor,
                      border: effectiveBorder,
                      boxShadow: boxShadow,
                      borderRadius:
                          canUseBorderRadius ? effectiveBorderRadius : null,
                    )
                  : null,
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
            border: _safeCircleBorder(effectiveBorder),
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
            borderRadius: canUseBorderRadius
                ? (effectiveBorderRadius ??
                    BorderRadius.circular(effectiveSize * 0.25))
                : null,
          ),
          child: emoji,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final countryTheme = CountryWidgetTheme.maybeOf(context);
    final effectiveBuilder = builder ?? countryTheme?.flagBuilder;

    Widget wrapSemantics(Widget widget) {
      if (!includeSemantics) {
        return ExcludeSemantics(child: widget);
      }
      final label = semanticLabel ??
          country.isoLocalizedShortNameOrDefault(
            locale ?? context.currentLocale,
          );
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
        false;
    final effectiveBackgroundColor =
        backgroundColor ?? countryTheme?.flagBackgroundColor;
    final effectiveBorder = border ?? countryTheme?.flagBorder;
    final effectiveBorderRadius =
        borderRadius ?? countryTheme?.flagBorderRadius;

    final CountryFlagDisplayMode resolvedMode;
    if (effectiveForceAlpha2) {
      resolvedMode = CountryFlagDisplayMode.alpha2Badge;
    } else {
      final requestedMode = displayMode ??
          countryTheme?.flagDisplayMode ??
          CountryFlagDisplayMode.vector;
      resolvedMode = switch (requestedMode) {
        CountryFlagDisplayMode.vector => CountryFlagDisplayMode.vector,
        CountryFlagDisplayMode.alpha2Badge =>
          CountryFlagDisplayMode.alpha2Badge,
        CountryFlagDisplayMode.emojiWithVectorFallback =>
          _platformLacksReliableFlagEmoji
              ? CountryFlagDisplayMode.vector
              : CountryFlagDisplayMode.emoji,
        CountryFlagDisplayMode.emoji =>
          (effectiveWindowsFallback &&
                  defaultTargetPlatform == TargetPlatform.windows)
              ? CountryFlagDisplayMode.alpha2Badge
              : CountryFlagDisplayMode.emoji,
      };
    }

    final child = switch (resolvedMode) {
      CountryFlagDisplayMode.vector => _buildVectorFlag(
          theme,
          effectiveSize,
          effectiveShape,
          effectiveBackgroundColor,
          effectiveBorder,
          effectiveBorderRadius,
        ),
      CountryFlagDisplayMode.alpha2Badge => _buildAlpha2Badge(
          theme,
          effectiveSize,
          effectiveShape,
          effectiveBackgroundColor,
          effectiveBorder,
          effectiveBorderRadius,
        ),
      CountryFlagDisplayMode.emoji ||
      CountryFlagDisplayMode.emojiWithVectorFallback =>
        _buildEmojiFlag(
          theme,
          effectiveSize,
          effectiveShape,
          effectiveBackgroundColor,
          effectiveBorder,
          effectiveBorderRadius,
        ),
    };

    return wrapSemantics(child);
  }
}
