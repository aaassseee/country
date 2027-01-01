import 'package:flutter/material.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_flag.dart';
import 'country_picker.dart';
import 'country_widget_theme.dart';

/// Presentation style used when tapping a country picker trigger.
enum CountryPickerMode {
  /// Opens a modal bottom sheet ([showCountryPickerBottomSheet]).
  bottomSheet,

  /// Opens a dialog ([showCountryPickerDialog]).
  dialog,
}

/// A [FormField] that displays the selected [Country] inside an [InputDecorator]
/// and opens a searchable country picker bottom sheet, dialog, or custom
/// [pickerLauncher] when tapped.
class CountryPickerFormField extends FormField<Country> {
  /// Creates a [CountryPickerFormField].
  CountryPickerFormField({
    super.key,
    super.initialValue,
    super.onSaved,
    super.validator,
    super.autovalidateMode,
    super.enabled = true,
    ValueChanged<Country?>? onChanged,
    Iterable<Country> selectableCountries = Countries.values,
    Iterable<Country>? favoriteCountries,
    Iterable<Country>? excludedCountries,
    CountryPickerMode? pickerMode,
    CountryPickerLauncher? pickerLauncher,
    String? pickerTitle,
    Widget? pickerTitleWidget,
    bool showSearch = true,
    bool autofocusSearch = false,
    String? searchHintText,
    InputDecoration? searchDecoration,
    CountrySearchFieldBuilder? searchFieldBuilder,
    String? favoriteSectionTitle,
    String? allSectionTitle,
    bool showSectionHeaders = true,
    CountryPickerItemBuilder? pickerItemBuilder,
    CountryWidgetBuilder? pickerTitleBuilder,
    CountryWidgetBuilder? pickerSubtitleBuilder,
    WidgetBuilder? pickerEmptyBuilder,
    CountryFilterMatcher? filterMatcher,
    Comparator<Country>? comparator,
    Color? pickerBackgroundColor,
    ShapeBorder? pickerShape,
    double pickerInitialChildSize = 0.75,
    double pickerMaxWidth = 480,
    double pickerMaxHeight = 600,
    InputDecoration decoration = const InputDecoration(),
    String? hintText,
    TextStyle? hintStyle,
    TextStyle? selectedTextStyle,
    WidgetBuilder? placeholderBuilder,
    bool showFlag = true,
    double flagSize = 20,
    CountryFlagShape? flagShape,
    CountryFlagBuilder? flagBuilder,
    bool showCallingCode = false,
    bool showCurrencyCode = false,
    bool showAlpha2 = false,
    bool allowClear = false,
    bool sortByName = true,
    Widget? trailingIcon,
    Widget? clearIcon,
    String clearTooltip = 'Clear selection',
    BorderRadius? borderRadius,
    FocusNode? focusNode,
    bool autofocus = false,
    MouseCursor? mouseCursor,
    CountryWidgetBuilder? selectedBuilder,
    Locale? locale,
  }) : super(
          builder: (field) {
            final context = field.context;
            final theme = Theme.of(context);
            final countryTheme = CountryWidgetTheme.maybeOf(context);
            final effectiveLocale = locale ?? context.currentLocale;
            final effectiveMode = pickerMode ??
                countryTheme?.pickerMode ??
                CountryPickerMode.bottomSheet;
            final selected = field.value;

            Future<void> openPicker() async {
              if (!enabled) return;
              final Country? picked;
              if (pickerLauncher != null) {
                picked = await pickerLauncher(context, selected);
              } else if (effectiveMode == CountryPickerMode.bottomSheet) {
                picked = await showCountryPickerBottomSheet(
                  context: context,
                  selectableCountries: selectableCountries,
                  favoriteCountries: favoriteCountries,
                  excludedCountries: excludedCountries,
                  selectedCountry: selected,
                  title: pickerTitle,
                  titleWidget: pickerTitleWidget,
                  sortByName: sortByName,
                  comparator: comparator,
                  filterMatcher: filterMatcher,
                  showSearch: showSearch,
                  autofocusSearch: autofocusSearch,
                  searchHintText: searchHintText,
                  searchDecoration: searchDecoration,
                  searchFieldBuilder: searchFieldBuilder,
                  favoriteSectionTitle: favoriteSectionTitle,
                  allSectionTitle: allSectionTitle,
                  showSectionHeaders: showSectionHeaders,
                  showFlag: showFlag,
                  flagShape: flagShape,
                  flagBuilder: flagBuilder,
                  showCallingCode: showCallingCode,
                  showCurrencyCode: showCurrencyCode,
                  showAlpha2: showAlpha2,
                  itemBuilder: pickerItemBuilder,
                  titleBuilder: pickerTitleBuilder,
                  subtitleBuilder: pickerSubtitleBuilder,
                  emptyBuilder: pickerEmptyBuilder,
                  backgroundColor: pickerBackgroundColor,
                  shape: pickerShape,
                  initialChildSize: pickerInitialChildSize,
                  locale: effectiveLocale,
                );
              } else {
                picked = await showCountryPickerDialog(
                  context: context,
                  selectableCountries: selectableCountries,
                  favoriteCountries: favoriteCountries,
                  excludedCountries: excludedCountries,
                  selectedCountry: selected,
                  title: pickerTitle ?? 'Select country',
                  titleWidget: pickerTitleWidget,
                  sortByName: sortByName,
                  comparator: comparator,
                  filterMatcher: filterMatcher,
                  showSearch: showSearch,
                  autofocusSearch: autofocusSearch,
                  searchHintText: searchHintText,
                  searchDecoration: searchDecoration,
                  searchFieldBuilder: searchFieldBuilder,
                  favoriteSectionTitle: favoriteSectionTitle,
                  allSectionTitle: allSectionTitle,
                  showSectionHeaders: showSectionHeaders,
                  showFlag: showFlag,
                  flagShape: flagShape,
                  flagBuilder: flagBuilder,
                  showCallingCode: showCallingCode,
                  showCurrencyCode: showCurrencyCode,
                  showAlpha2: showAlpha2,
                  itemBuilder: pickerItemBuilder,
                  titleBuilder: pickerTitleBuilder,
                  subtitleBuilder: pickerSubtitleBuilder,
                  emptyBuilder: pickerEmptyBuilder,
                  backgroundColor: pickerBackgroundColor,
                  shape: pickerShape,
                  maxWidth: pickerMaxWidth,
                  maxHeight: pickerMaxHeight,
                  locale: effectiveLocale,
                );
              }

              if (!field.mounted) return;
              if (picked != null) {
                field.didChange(picked);
                onChanged?.call(picked);
              }
            }

            final effectiveDecoration = decoration
                .applyDefaults(theme.inputDecorationTheme)
                .copyWith(
                  errorText: field.errorText,
                  enabled: enabled,
                  suffixIcon: decoration.suffixIcon ??
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (allowClear && selected != null && enabled)
                            IconButton(
                              icon: clearIcon ??
                                  const Icon(Icons.clear, size: 20),
                              tooltip: clearTooltip,
                              onPressed: () {
                                field.didChange(null);
                                onChanged?.call(null);
                              },
                            ),
                          Padding(
                            padding: const EdgeInsetsDirectional.only(end: 12),
                            child: trailingIcon ??
                                const Icon(Icons.arrow_drop_down),
                          ),
                        ],
                      ),
                );

            Widget content;
            if (selected == null) {
              content = placeholderBuilder != null
                  ? placeholderBuilder(context)
                  : Text(
                      hintText ?? decoration.hintText ?? '',
                      style: hintStyle ??
                          theme.textTheme.bodyLarge?.copyWith(
                            color: theme.hintColor,
                          ),
                      overflow: TextOverflow.ellipsis,
                    );
            } else if (selectedBuilder != null) {
              content = selectedBuilder(context, selected);
            } else {
              final suffixParts = <String>[
                if (showAlpha2) selected.alpha2,
                if (showCallingCode) selected.dialCode,
                if (showCurrencyCode) selected.currencyCode,
              ];
              final text = suffixParts.isEmpty
                  ? selected.isoLocalizedShortNameOrDefault(effectiveLocale)
                  : '${selected.isoLocalizedShortNameOrDefault(effectiveLocale)} (${suffixParts.join(' · ')})';
              content = Row(
                children: [
                  if (showFlag) ...[
                    CountryFlag(
                      country: selected,
                      size: flagSize,
                      shape: flagShape,
                      builder: flagBuilder,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      text,
                      style: selectedTextStyle ?? theme.textTheme.bodyLarge,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              );
            }

            return InkWell(
              onTap: enabled ? openPicker : null,
              focusNode: focusNode,
              autofocus: autofocus,
              mouseCursor: mouseCursor,
              borderRadius: borderRadius ?? BorderRadius.circular(4),
              child: InputDecorator(
                decoration: effectiveDecoration,
                isEmpty: selected == null,
                child: content,
              ),
            );
          },
        );
}
