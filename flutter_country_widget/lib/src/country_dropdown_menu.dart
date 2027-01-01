import 'package:flutter/material.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_flag.dart';
import 'widget.dart';

/// A Material 3 [DropdownMenu] for selecting and filtering countries with
/// built-in search, favorite prioritization, and localized display names.
class CountryDropdownMenu extends StatelessWidget {
  /// Creates a [CountryDropdownMenu].
  const CountryDropdownMenu({
    super.key,
    this.selectableCountries = Countries.values,
    this.favoriteCountries = const [],
    this.excludedCountries = const [],
    this.initialSelection,
    this.onSelected,
    this.type = CountryDropDownButtonType.name,
    this.showFlag = true,
    this.sortByName = true,
    this.enableFilter = true,
    this.enableSearch = true,
    this.requestFocusOnTap = true,
    this.enabled = true,
    this.label,
    this.hintText,
    this.helperText,
    this.errorText,
    this.width,
    this.menuHeight = 320,
    this.controller,
    this.focusNode,
    this.leadingIcon,
    this.trailingIcon,
    this.inputDecorationTheme,
    this.menuStyle,
    this.expandedInsets,
    this.labelBuilder,
    this.locale,
  });

  /// Pool of selectable countries.
  final Iterable<Country> selectableCountries;

  /// Countries pinned at the top of the menu.
  final Iterable<Country> favoriteCountries;

  /// Countries excluded from selection.
  final Iterable<Country> excludedCountries;

  /// Initially selected country.
  final Country? initialSelection;

  /// Called when a country is selected from the menu.
  final ValueChanged<Country?>? onSelected;

  /// Pre-defined label format when [labelBuilder] is `null`.
  final CountryDropDownButtonType type;

  /// Whether to render [CountryFlag] as the leading icon of each menu entry.
  final bool showFlag;

  /// Whether to sort countries alphabetically by localized short name.
  final bool sortByName;

  /// Whether typing filters the dropdown entries.
  final bool enableFilter;

  /// Whether typing highlights matching entries.
  final bool enableSearch;

  /// Whether tapping the field focuses the text input for filtering.
  final bool requestFocusOnTap;

  /// Whether the dropdown menu is interactive.
  final bool enabled;

  /// Optional label widget for the text field.
  final Widget? label;

  /// Optional hint text inside the text field.
  final String? hintText;

  /// Optional helper text below the text field.
  final String? helperText;

  /// Optional error text below the text field.
  final String? errorText;

  /// Optional fixed width of the menu trigger.
  final double? width;

  /// Maximum height of the dropdown overlay menu.
  final double? menuHeight;

  /// Optional [TextEditingController] for the input field.
  final TextEditingController? controller;

  /// Optional [FocusNode] for the input field.
  final FocusNode? focusNode;

  /// Optional leading icon inside the text field.
  final Widget? leadingIcon;

  /// Optional trailing icon inside the text field.
  final Widget? trailingIcon;

  /// Custom [InputDecorationTheme] for the text field.
  final InputDecorationTheme? inputDecorationTheme;

  /// Custom [MenuStyle] for the dropdown menu.
  final MenuStyle? menuStyle;

  /// Optional expanded insets for filling available width.
  final EdgeInsetsGeometry? expandedInsets;

  /// Custom text label generator for each [Country] entry.
  final String Function(BuildContext context, Country country)? labelBuilder;

  /// Optional [Locale] override.
  final Locale? locale;

  String _entryLabel(BuildContext context, Country country, Locale locale) {
    if (labelBuilder != null) {
      return labelBuilder!(context, country);
    }
    return switch (type) {
      CountryDropDownButtonType.name =>
        country.isoLocalizedShortNameOrDefault(locale),
      CountryDropDownButtonType.callingCode =>
        '${country.dialCode} ${country.isoLocalizedShortNameOrDefault(locale)}',
      CountryDropDownButtonType.currency =>
        '${country.currencyCode} · ${country.isoLocalizedShortNameOrDefault(locale)}',
    };
  }

  @override
  Widget build(BuildContext context) {
    final effectiveLocale = locale ?? context.currentLocale;
    var countries = selectableCountries.exclude(excludedCountries);
    if (sortByName) {
      countries = countries.sortedByName(effectiveLocale);
    }
    if (favoriteCountries.isNotEmpty) {
      countries = countries.prioritize(favoriteCountries);
    }

    return DropdownMenu<Country>(
      initialSelection: initialSelection,
      onSelected: onSelected,
      enabled: enabled,
      enableFilter: enableFilter,
      enableSearch: enableSearch,
      requestFocusOnTap: requestFocusOnTap,
      label: label,
      hintText: hintText,
      helperText: helperText,
      errorText: errorText,
      width: width,
      menuHeight: menuHeight,
      controller: controller,
      focusNode: focusNode,
      leadingIcon: leadingIcon,
      trailingIcon: trailingIcon,
      inputDecorationTheme: inputDecorationTheme,
      menuStyle: menuStyle,
      expandedInsets: expandedInsets,
      filterCallback: (entries, filter) {
        final trimmed = filter.trim();
        if (trimmed.isEmpty) {
          return entries;
        }
        return entries
            .where((entry) =>
                entry.value.matchesQuery(trimmed, locale: effectiveLocale))
            .toList();
      },
      dropdownMenuEntries: [
        for (final country in countries)
          DropdownMenuEntry<Country>(
            value: country,
            label: _entryLabel(context, country, effectiveLocale),
            leadingIcon:
                showFlag ? CountryFlag(country: country, size: 20) : null,
          ),
      ],
    );
  }
}
