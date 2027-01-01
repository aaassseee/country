import 'package:flutter/material.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_flag.dart';
import 'country_picker.dart';

/// Presentation style used when tapping a country picker trigger.
enum CountryPickerMode {
  /// Opens a modal bottom sheet ([showCountryPickerBottomSheet]).
  bottomSheet,

  /// Opens a dialog ([showCountryPickerDialog]).
  dialog,
}

/// A [FormField] that displays the selected [Country] inside an [InputDecorator]
/// and opens a searchable country picker bottom sheet or dialog when tapped.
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
    Iterable<Country> favoriteCountries = const [],
    Iterable<Country> excludedCountries = const [],
    CountryPickerMode pickerMode = CountryPickerMode.bottomSheet,
    String? pickerTitle,
    String searchHintText = 'Search country, code, or dial code',
    InputDecoration decoration = const InputDecoration(),
    String? hintText,
    bool showFlag = true,
    bool showCallingCode = false,
    bool showCurrencyCode = false,
    bool allowClear = false,
    bool sortByName = true,
    Widget Function(BuildContext context, Country country)? selectedBuilder,
    Locale? locale,
  }) : super(
          builder: (field) {
            final context = field.context;
            final theme = Theme.of(context);
            final effectiveLocale = locale ?? context.currentLocale;
            final selected = field.value;

            Future<void> openPicker() async {
              if (!enabled) return;
              final Country? picked;
              if (pickerMode == CountryPickerMode.bottomSheet) {
                picked = await showCountryPickerBottomSheet(
                  context: context,
                  selectableCountries: selectableCountries,
                  favoriteCountries: favoriteCountries,
                  excludedCountries: excludedCountries,
                  selectedCountry: selected,
                  title: pickerTitle,
                  sortByName: sortByName,
                  searchHintText: searchHintText,
                  showFlag: showFlag,
                  showCallingCode: showCallingCode,
                  showCurrencyCode: showCurrencyCode,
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
                  sortByName: sortByName,
                  searchHintText: searchHintText,
                  showFlag: showFlag,
                  showCallingCode: showCallingCode,
                  showCurrencyCode: showCurrencyCode,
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
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (allowClear && selected != null && enabled)
                        IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          tooltip: 'Clear selection',
                          onPressed: () {
                            field.didChange(null);
                            onChanged?.call(null);
                          },
                        ),
                      const Padding(
                        padding: EdgeInsetsDirectional.only(end: 12),
                        child: Icon(Icons.arrow_drop_down),
                      ),
                    ],
                  ),
                );

            Widget content;
            if (selected == null) {
              content = Text(
                hintText ?? decoration.hintText ?? '',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.hintColor,
                ),
                overflow: TextOverflow.ellipsis,
              );
            } else if (selectedBuilder != null) {
              content = selectedBuilder(context, selected);
            } else {
              final suffixParts = <String>[
                if (showCallingCode) selected.dialCode,
                if (showCurrencyCode) selected.currencyCode,
              ];
              final text = suffixParts.isEmpty
                  ? selected.isoLocalizedShortNameOrDefault(effectiveLocale)
                  : '${selected.isoLocalizedShortNameOrDefault(effectiveLocale)} (${suffixParts.join(' · ')})';
              content = Row(
                children: [
                  if (showFlag) ...[
                    CountryFlag(country: selected, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      text,
                      style: theme.textTheme.bodyLarge,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              );
            }

            return InkWell(
              onTap: enabled ? openPicker : null,
              borderRadius: BorderRadius.circular(4),
              child: InputDecorator(
                decoration: effectiveDecoration,
                isEmpty: selected == null,
                child: content,
              ),
            );
          },
        );
}
