import 'package:flutter/material.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_flag.dart';
import 'country_widget_theme.dart';
import 'widget.dart';

/// Builder for creating a custom [DropdownMenuEntry] for a [Country].
typedef CountryDropdownMenuEntryBuilder = DropdownMenuEntry<Country> Function(
  BuildContext context,
  Country country,
);

/// A Material 3 [DropdownMenu] for selecting and filtering countries with
/// built-in search, favorite prioritization, custom entry/flag builders,
/// custom filtering/sorting, and [CountryWidgetTheme] support.
class CountryDropdownMenu extends StatelessWidget {
  /// Creates a [CountryDropdownMenu].
  const CountryDropdownMenu({
    super.key,
    this.selectableCountries = Countries.values,
    this.favoriteCountries,
    this.excludedCountries,
    this.initialSelection,
    this.onSelected,
    this.type = CountryDropDownButtonType.name,
    this.showFlag = true,
    this.flagSize = 20,
    this.flagShape,
    this.flagBuilder,
    this.sortByName = true,
    this.comparator,
    this.filterMatcher,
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
    this.selectedTrailingIcon,
    this.textStyle,
    this.textAlign = TextAlign.start,
    this.inputDecorationTheme,
    this.menuStyle,
    this.expandedInsets,
    this.alignmentOffset,
    this.closeBehavior = DropdownMenuCloseBehavior.all,
    this.searchCallback,
    this.labelBuilder,
    this.entryBuilder,
    this.locale,
  });

  /// Pool of selectable countries.
  final Iterable<Country> selectableCountries;

  /// Countries pinned at the top of the menu.
  ///
  /// Falls back to [CountryWidgetTheme.favoriteCountries].
  final Iterable<Country>? favoriteCountries;

  /// Countries excluded from selection.
  ///
  /// Falls back to [CountryWidgetTheme.excludedCountries].
  final Iterable<Country>? excludedCountries;

  /// Initially selected country.
  final Country? initialSelection;

  /// Called when a country is selected from the menu.
  final ValueChanged<Country?>? onSelected;

  /// Pre-defined label format when [labelBuilder] and [entryBuilder] are `null`.
  final CountryDropDownButtonType type;

  /// Whether to render [CountryFlag] as the leading icon of each menu entry.
  final bool showFlag;

  /// Size of the embedded [CountryFlag].
  final double flagSize;

  /// Shape override for the embedded [CountryFlag].
  final CountryFlagShape? flagShape;

  /// Custom flag widget builder.
  final CountryFlagBuilder? flagBuilder;

  /// Whether to sort countries alphabetically by localized short name when no
  /// [comparator] is provided.
  final bool sortByName;

  /// Custom country comparator overriding alphabetical sorting.
  final Comparator<Country>? comparator;

  /// Custom search predicate overriding [CountryExtension.matchesQuery].
  final CountryFilterMatcher? filterMatcher;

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

  /// Optional trailing icon shown while the menu is open.
  final Widget? selectedTrailingIcon;

  /// Text style for the text input field.
  final TextStyle? textStyle;

  /// Horizontal text alignment inside the input field.
  final TextAlign textAlign;

  /// Custom [InputDecorationTheme] for the text field.
  final InputDecorationTheme? inputDecorationTheme;

  /// Custom [MenuStyle] for the dropdown menu.
  final MenuStyle? menuStyle;

  /// Optional expanded insets for filling available width.
  final EdgeInsetsGeometry? expandedInsets;

  /// Optional alignment offset for the overlay menu.
  final Offset? alignmentOffset;

  /// Controls how menus close when an entry is selected.
  final DropdownMenuCloseBehavior closeBehavior;

  /// Custom search callback passed to [DropdownMenu.searchCallback].
  final SearchCallback<Country>? searchCallback;

  /// Custom text label generator for each [Country] entry.
  final CountryLabelBuilder? labelBuilder;

  /// Full entry builder overriding the default [DropdownMenuEntry] creation.
  final CountryDropdownMenuEntryBuilder? entryBuilder;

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
    final countryTheme = CountryWidgetTheme.maybeOf(context);
    final effectiveLocale = locale ?? context.currentLocale;
    final effectiveExcluded =
        excludedCountries ?? countryTheme?.excludedCountries ?? const [];
    final effectiveFavorites =
        favoriteCountries ?? countryTheme?.favoriteCountries ?? const [];
    final effectiveComparator = comparator ?? countryTheme?.comparator;
    final effectiveMatcher = filterMatcher ?? countryTheme?.filterMatcher;

    var countries = selectableCountries.exclude(effectiveExcluded);
    if (effectiveComparator != null) {
      countries = List<Country>.of(countries)..sort(effectiveComparator);
    } else if (sortByName) {
      countries = countries.sortedByName(effectiveLocale);
    }
    if (effectiveFavorites.isNotEmpty) {
      countries = countries.prioritize(effectiveFavorites);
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
      selectedTrailingIcon: selectedTrailingIcon,
      textStyle: textStyle,
      textAlign: textAlign,
      inputDecorationTheme: inputDecorationTheme,
      menuStyle: menuStyle,
      expandedInsets: expandedInsets,
      alignmentOffset: alignmentOffset,
      closeBehavior: closeBehavior,
      searchCallback: searchCallback,
      filterCallback: (entries, filter) {
        final trimmed = filter.trim();
        if (trimmed.isEmpty) {
          return entries;
        }
        return entries.where((entry) {
          if (effectiveMatcher != null) {
            return effectiveMatcher(entry.value, trimmed, effectiveLocale);
          }
          return entry.value.matchesQuery(trimmed, locale: effectiveLocale);
        }).toList();
      },
      dropdownMenuEntries: [
        for (final country in countries)
          entryBuilder != null
              ? entryBuilder!(context, country)
              : DropdownMenuEntry<Country>(
                  value: country,
                  label: _entryLabel(context, country, effectiveLocale),
                  leadingIcon: showFlag
                      ? CountryFlag(
                          country: country,
                          size: flagSize,
                          shape: flagShape,
                          builder: flagBuilder,
                        )
                      : null,
                ),
      ],
    );
  }
}
