import 'package:flutter/material.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_flag.dart';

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
/// - [FilterChip] when [onSelected] is provided
/// - [InputChip] when [onDeleted] is provided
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
    this.selected = false,
    this.onPressed,
    this.onSelected,
    this.onDeleted,
    this.deleteIcon,
    this.labelBuilder,
    this.backgroundColor,
    this.selectedColor,
    this.side,
    this.shape,
    this.padding,
    this.labelStyle,
    this.locale,
  });

  /// The country displayed in this chip.
  final Country country;

  /// Label format used when [labelBuilder] is `null`.
  final CountryChipLabelType labelType;

  /// Whether to show [CountryFlag] as the chip avatar.
  final bool showFlag;

  /// Flag size when [showFlag] is `true`.
  final double flagSize;

  /// Whether the chip is currently selected (used with [onSelected] or [onDeleted]).
  final bool selected;

  /// Called when the chip is tapped as an [ActionChip].
  final VoidCallback? onPressed;

  /// Called when the chip's selection toggles as a [FilterChip].
  final ValueChanged<bool>? onSelected;

  /// Called when the delete icon is tapped as an [InputChip].
  final VoidCallback? onDeleted;

  /// Custom delete icon widget when [onDeleted] is provided.
  final Widget? deleteIcon;

  /// Custom label widget builder overriding [labelType].
  final Widget Function(BuildContext context, Country country)? labelBuilder;

  /// Background color of the chip.
  final Color? backgroundColor;

  /// Background color when [selected] is `true`.
  final Color? selectedColor;

  /// Border side of the chip.
  final BorderSide? side;

  /// Shape of the chip.
  final OutlinedBorder? shape;

  /// Inner padding of the chip.
  final EdgeInsetsGeometry? padding;

  /// Text style applied to the label.
  final TextStyle? labelStyle;

  /// Optional locale override for localized country names.
  final Locale? locale;

  String _resolveLabel(BuildContext context) {
    final effectiveLocale = locale ?? context.currentLocale;
    return switch (labelType) {
      CountryChipLabelType.name =>
        country.isoLocalizedShortNameOrDefault(effectiveLocale),
      CountryChipLabelType.callingCode => country.dialCode,
      CountryChipLabelType.currency => country.currencyCode,
      CountryChipLabelType.alpha2 => country.alpha2,
      CountryChipLabelType.alpha3 => country.alpha3,
    };
  }

  @override
  Widget build(BuildContext context) {
    final avatar = showFlag
        ? CountryFlag(country: country, size: flagSize)
        : null;
    final label = labelBuilder != null
        ? labelBuilder!(context, country)
        : Text(_resolveLabel(context));

    if (onSelected != null) {
      return FilterChip(
        avatar: avatar,
        label: label,
        selected: selected,
        onSelected: onSelected,
        backgroundColor: backgroundColor,
        selectedColor: selectedColor,
        side: side,
        shape: shape,
        padding: padding,
        labelStyle: labelStyle,
      );
    }

    if (onDeleted != null) {
      return InputChip(
        avatar: avatar,
        label: label,
        selected: selected,
        onPressed: onPressed,
        onDeleted: onDeleted,
        deleteIcon: deleteIcon,
        backgroundColor: backgroundColor,
        selectedColor: selectedColor,
        side: side,
        shape: shape,
        padding: padding,
        labelStyle: labelStyle,
      );
    }

    if (onPressed != null) {
      return ActionChip(
        avatar: avatar,
        label: label,
        onPressed: onPressed,
        backgroundColor: backgroundColor,
        side: side,
        shape: shape,
        padding: padding,
        labelStyle: labelStyle,
      );
    }

    return Chip(
      avatar: avatar,
      label: label,
      backgroundColor: backgroundColor,
      side: side,
      shape: shape,
      padding: padding,
      labelStyle: labelStyle,
    );
  }
}
