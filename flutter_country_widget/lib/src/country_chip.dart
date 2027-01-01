import 'package:flutter/material.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_flag.dart';
import 'country_widget_theme.dart';

/// Pre-defined label formats for [CountryChip].
enum CountryChipLabelType {
  /// Localized country short name (e.g. `Hong Kong`).
  name,

  /// International dial code (e.g. `+852`).
  callingCode,

  /// ISO 4217 currency code (e.g. `HKD`).
  currency,

  /// ISO 3166-1 alpha-2 code (e.g. `HK`).
  alpha2,

  /// ISO 3166-1 alpha-3 code (e.g. `HKG`).
  alpha3,
}

/// A compact Material chip displaying a [Country] with its flag and formatted
/// label.
///
/// Automatically chooses the appropriate Material chip variant:
/// - [InputChip] when [onDeleted] is provided (also supports [onSelected] or [onPressed])
/// - [FilterChip] when [onSelected] is provided
/// - [ActionChip] when [onPressed] is provided
/// - [Chip] otherwise
class CountryChip extends StatelessWidget {
  /// Creates a [CountryChip] for [country].
  const CountryChip({
    super.key,
    required this.country,
    this.labelType = CountryChipLabelType.name,
    this.showFlag = true,
    this.flagSize = 16,
    this.flagShape,
    this.flagDisplayMode,
    this.forceAlpha2Badge,
    this.flagBuilder,
    this.avatar,
    this.selected = false,
    this.isEnabled = true,
    this.onPressed,
    this.onSelected,
    this.onDeleted,
    this.deleteIcon,
    this.deleteIconColor,
    this.deleteButtonTooltipMessage,
    this.labelBuilder,
    this.backgroundColor,
    this.selectedColor,
    this.disabledColor,
    this.shadowColor,
    this.surfaceTintColor,
    this.checkmarkColor,
    this.showCheckmark,
    this.elevation,
    this.pressElevation,
    this.side,
    this.shape,
    this.padding,
    this.labelPadding,
    this.labelStyle,
    this.visualDensity,
    this.materialTapTargetSize,
    this.tooltip,
    this.clipBehavior = Clip.none,
    this.avatarBoxConstraints,
    this.deleteIconBoxConstraints,
    this.precomputedLabel,
    this.locale,
  });

  /// The country displayed in this chip.
  final Country country;

  /// Label format used when [labelBuilder] is `null`.
  final CountryChipLabelType labelType;

  /// Whether to show [CountryFlag] as the chip avatar (when [avatar] is `null`).
  final bool showFlag;

  /// Flag size when [showFlag] is `true`. Defaults to `16` for compact chips.
  final double flagSize;

  /// Optional shape override for the embedded [CountryFlag].
  final CountryFlagShape? flagShape;

  /// Optional display mode override for the embedded [CountryFlag].
  final CountryFlagDisplayMode? flagDisplayMode;

  /// Optional alpha-2 badge override for the embedded [CountryFlag].
  final bool? forceAlpha2Badge;

  /// Optional custom flag widget builder.
  final CountryFlagBuilder? flagBuilder;

  /// Optional custom avatar widget replacing the flag entirely.
  final Widget? avatar;

  /// Whether the chip is currently selected (used with [onSelected] or [onDeleted]).
  final bool selected;

  /// Whether the chip is enabled for interaction.
  final bool isEnabled;

  /// Called when the chip is tapped as an [ActionChip] or [InputChip].
  final VoidCallback? onPressed;

  /// Called when the chip's selection toggles as a [FilterChip].
  final ValueChanged<bool>? onSelected;

  /// Called when the delete icon is tapped as an [InputChip].
  final VoidCallback? onDeleted;

  /// Custom delete icon widget when [onDeleted] is provided.
  final Widget? deleteIcon;

  /// Color of the delete icon when [onDeleted] is provided.
  final Color? deleteIconColor;

  /// Tooltip message shown for the delete button.
  final String? deleteButtonTooltipMessage;

  /// Custom label widget builder overriding [labelType].
  final CountryWidgetBuilder? labelBuilder;

  /// Background color of the chip.
  final Color? backgroundColor;

  /// Background color when [selected] is `true`.
  final Color? selectedColor;

  /// Background color when [isEnabled] is `false`.
  final Color? disabledColor;

  /// Shadow color of the chip.
  final Color? shadowColor;

  /// Surface tint color of the chip.
  final Color? surfaceTintColor;

  /// Checkmark color for [FilterChip] / [InputChip].
  final Color? checkmarkColor;

  /// Whether to display a checkmark when [selected] is `true`.
  final bool? showCheckmark;

  /// Resting elevation of the chip.
  final double? elevation;

  /// Elevation when pressed.
  final double? pressElevation;

  /// Border side of the chip.
  final BorderSide? side;

  /// Shape of the chip.
  final OutlinedBorder? shape;

  /// Inner padding of the chip.
  final EdgeInsetsGeometry? padding;

  /// Padding around the label.
  final EdgeInsetsGeometry? labelPadding;

  /// Text style applied to the label.
  final TextStyle? labelStyle;

  /// Visual density of the chip.
  final VisualDensity? visualDensity;

  /// Tap target size of the chip.
  final MaterialTapTargetSize? materialTapTargetSize;

  /// Optional tooltip shown on long-press / hover.
  final String? tooltip;

  /// Clip behavior of the chip.
  final Clip clipBehavior;

  /// Constraints for the chip avatar.
  final BoxConstraints? avatarBoxConstraints;

  /// Constraints for the delete icon.
  final BoxConstraints? deleteIconBoxConstraints;

  /// Optional precomputed label string to avoid repeated locale resolution
  /// when rendering large collections of chips.
  final String? precomputedLabel;

  /// Optional locale override for localized country names.
  final Locale? locale;

  String _resolveLabel(BuildContext context, Locale? effectiveLocale) {
    if (precomputedLabel != null) {
      return precomputedLabel!;
    }
    return switch (labelType) {
      CountryChipLabelType.name => country.isoLocalizedShortNameOrDefault(
          effectiveLocale ?? context.currentLocale,
        ),
      CountryChipLabelType.callingCode => country.dialCode,
      CountryChipLabelType.currency => country.currencyCode,
      CountryChipLabelType.alpha2 => country.alpha2,
      CountryChipLabelType.alpha3 => country.alpha3,
    };
  }

  @override
  Widget build(BuildContext context) {
    final flagNeedsSemantics =
        labelBuilder == null && labelType != CountryChipLabelType.name;
    final needsLocale = (avatar == null && showFlag && flagNeedsSemantics) ||
        (labelBuilder == null &&
            precomputedLabel == null &&
            labelType == CountryChipLabelType.name);
    final effectiveLocale =
        needsLocale ? (locale ?? context.currentLocale) : locale;
    final effectiveAvatar = avatar ??
        (showFlag
            ? CountryFlag(
                country: country,
                size: flagSize,
                shape: flagShape,
                displayMode: flagDisplayMode,
                forceAlpha2Badge: forceAlpha2Badge,
                includeSemantics: flagNeedsSemantics,
                locale: effectiveLocale,
                builder: flagBuilder,
              )
            : null);
    final label = labelBuilder != null
        ? labelBuilder!(context, country)
        : Text(_resolveLabel(context, effectiveLocale));

    if (onDeleted != null) {
      return InputChip(
        avatar: effectiveAvatar,
        label: label,
        selected: selected,
        isEnabled: isEnabled,
        onPressed: onSelected == null && isEnabled ? onPressed : null,
        onSelected: isEnabled ? onSelected : null,
        onDeleted: isEnabled ? onDeleted : null,
        deleteIcon: deleteIcon,
        deleteIconColor: deleteIconColor,
        deleteButtonTooltipMessage: deleteButtonTooltipMessage,
        backgroundColor: backgroundColor,
        selectedColor: selectedColor,
        disabledColor: disabledColor,
        shadowColor: shadowColor,
        surfaceTintColor: surfaceTintColor,
        checkmarkColor: checkmarkColor,
        showCheckmark: showCheckmark,
        elevation: elevation,
        pressElevation: pressElevation,
        side: side,
        shape: shape,
        padding: padding,
        labelPadding: labelPadding,
        labelStyle: labelStyle,
        visualDensity: visualDensity,
        materialTapTargetSize: materialTapTargetSize,
        tooltip: tooltip,
        clipBehavior: clipBehavior,
        avatarBoxConstraints: avatarBoxConstraints,
        deleteIconBoxConstraints: deleteIconBoxConstraints,
      );
    }

    if (onSelected != null) {
      return FilterChip(
        avatar: effectiveAvatar,
        label: label,
        selected: selected,
        onSelected: isEnabled ? onSelected : null,
        backgroundColor: backgroundColor,
        selectedColor: selectedColor,
        disabledColor: disabledColor,
        shadowColor: shadowColor,
        surfaceTintColor: surfaceTintColor,
        checkmarkColor: checkmarkColor,
        showCheckmark: showCheckmark,
        elevation: elevation,
        pressElevation: pressElevation,
        side: side,
        shape: shape,
        padding: padding,
        labelPadding: labelPadding,
        labelStyle: labelStyle,
        visualDensity: visualDensity,
        materialTapTargetSize: materialTapTargetSize,
        tooltip: tooltip,
        clipBehavior: clipBehavior,
        avatarBoxConstraints: avatarBoxConstraints,
      );
    }

    if (onPressed != null) {
      return ActionChip(
        avatar: effectiveAvatar,
        label: label,
        onPressed: isEnabled ? onPressed : null,
        backgroundColor: backgroundColor,
        disabledColor: disabledColor,
        shadowColor: shadowColor,
        surfaceTintColor: surfaceTintColor,
        elevation: elevation,
        pressElevation: pressElevation,
        side: side,
        shape: shape,
        padding: padding,
        labelPadding: labelPadding,
        labelStyle: labelStyle,
        visualDensity: visualDensity,
        materialTapTargetSize: materialTapTargetSize,
        tooltip: tooltip,
        clipBehavior: clipBehavior,
        avatarBoxConstraints: avatarBoxConstraints,
      );
    }

    final chip = Chip(
      avatar: effectiveAvatar,
      label: label,
      backgroundColor: backgroundColor,
      shadowColor: shadowColor,
      surfaceTintColor: surfaceTintColor,
      elevation: elevation,
      side: side,
      shape: shape,
      padding: padding,
      labelPadding: labelPadding,
      labelStyle: labelStyle,
      visualDensity: visualDensity,
      materialTapTargetSize: materialTapTargetSize,
      clipBehavior: clipBehavior,
      avatarBoxConstraints: avatarBoxConstraints,
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: chip);
    }
    return chip;
  }
}
