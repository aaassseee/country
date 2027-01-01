import 'package:flutter/material.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_flag.dart';

/// Builder for customizing rows inside [CountryPicker].
typedef CountryPickerItemBuilder = Widget Function(
  BuildContext context,
  Country country,
  bool isSelected,
);

/// A searchable, high-performance country picker widget that can be embedded
/// directly or presented via [showCountryPickerBottomSheet] /
/// [showCountryPickerDialog].
class CountryPicker extends StatefulWidget {
  /// Creates a searchable [CountryPicker].
  const CountryPicker({
    super.key,
    required this.onSelected,
    this.selectableCountries = Countries.values,
    this.favoriteCountries = const [],
    this.excludedCountries = const [],
    this.selectedCountry,
    this.sortByName = true,
    this.showSearch = true,
    this.autofocusSearch = false,
    this.searchHintText = 'Search country, code, or dial code',
    this.searchDecoration,
    this.favoriteSectionTitle = 'Popular',
    this.allSectionTitle = 'All countries',
    this.showFlag = true,
    this.showCallingCode = false,
    this.showCurrencyCode = false,
    this.showAlpha2 = false,
    this.itemBuilder,
    this.emptyBuilder,
    this.scrollController,
    this.locale,
  });

  /// Called when the user selects a country.
  final ValueChanged<Country> onSelected;

  /// Pool of selectable countries. Defaults to [Countries.values].
  final Iterable<Country> selectableCountries;

  /// Countries pinned at the top of the list when no search query is active.
  final Iterable<Country> favoriteCountries;

  /// Countries excluded from selection.
  final Iterable<Country> excludedCountries;

  /// Currently selected country, highlighted in the list.
  final Country? selectedCountry;

  /// Whether to sort countries alphabetically by localized short name.
  final bool sortByName;

  /// Whether to display the search bar above the list.
  final bool showSearch;

  /// Whether the search input should request focus automatically.
  final bool autofocusSearch;

  /// Placeholder text inside the search input.
  final String searchHintText;

  /// Optional custom [InputDecoration] for the search input.
  final InputDecoration? searchDecoration;

  /// Section header shown above [favoriteCountries]. Set to `null` to omit.
  final String? favoriteSectionTitle;

  /// Section header shown above the remaining countries when favorites exist.
  final String? allSectionTitle;

  /// Whether to render [CountryFlag] in the default row layout.
  final bool showFlag;

  /// Whether to show the international dial code (e.g. `+852`) in the default
  /// row layout.
  final bool showCallingCode;

  /// Whether to show the ISO 4217 currency code in the default row layout.
  final bool showCurrencyCode;

  /// Whether to show the ISO 3166-1 alpha-2 code in the default row layout.
  final bool showAlpha2;

  /// Custom row builder replacing the default [ListTile].
  final CountryPickerItemBuilder? itemBuilder;

  /// Custom widget shown when the search query yields no results.
  final WidgetBuilder? emptyBuilder;

  /// Optional [ScrollController] (e.g. from [DraggableScrollableSheet]).
  final ScrollController? scrollController;

  /// Optional [Locale] override for sorting, search, and display names.
  final Locale? locale;

  @override
  State<CountryPicker> createState() => _CountryPickerState();
}

sealed class _PickerEntry {
  const _PickerEntry();
}

final class _SectionHeaderEntry extends _PickerEntry {
  const _SectionHeaderEntry(this.title);
  final String title;
}

final class _CountryEntry extends _PickerEntry {
  const _CountryEntry(this.country);
  final Country country;
}

class _CountryPickerState extends State<CountryPicker> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_PickerEntry> _buildEntries(Locale locale) {
    var base = widget.selectableCountries.exclude(widget.excludedCountries);
    if (widget.sortByName) {
      base = base.sortedByName(locale);
    }

    if (_query.trim().isNotEmpty) {
      final matches = base.search(_query, locale: locale);
      return [for (final country in matches) _CountryEntry(country)];
    }

    final availableAlpha2 = {for (final c in base) c.alpha2};
    final favSet = <String>{};
    final favorites = <Country>[];
    for (final fav in widget.favoriteCountries) {
      if (availableAlpha2.contains(fav.alpha2) && favSet.add(fav.alpha2)) {
        favorites.add(fav);
      }
    }

    if (favorites.isEmpty) {
      return [for (final country in base) _CountryEntry(country)];
    }

    final remaining = [
      for (final country in base)
        if (!favSet.contains(country.alpha2)) country,
    ];

    return [
      if (widget.favoriteSectionTitle != null)
        _SectionHeaderEntry(widget.favoriteSectionTitle!),
      for (final country in favorites) _CountryEntry(country),
      if (remaining.isNotEmpty && widget.allSectionTitle != null)
        _SectionHeaderEntry(widget.allSectionTitle!),
      for (final country in remaining) _CountryEntry(country),
    ];
  }

  Widget _buildDefaultItem(
    BuildContext context,
    Country country,
    Locale locale,
    bool isSelected,
  ) {
    final theme = Theme.of(context);
    final trailingParts = <String>[
      if (widget.showAlpha2) country.alpha2,
      if (widget.showCurrencyCode) country.currencyCode,
      if (widget.showCallingCode) country.dialCode,
    ];

    return ListTile(
      leading: widget.showFlag ? CountryFlag(country: country, size: 24) : null,
      title: Text(country.isoLocalizedShortNameOrDefault(locale)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingParts.isNotEmpty)
            Text(
              trailingParts.join(' · '),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          if (isSelected) ...[
            if (trailingParts.isNotEmpty) const SizedBox(width: 8),
            Icon(Icons.check, color: theme.colorScheme.primary),
          ],
        ],
      ),
      selected: isSelected,
      onTap: () => widget.onSelected(country),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = widget.locale ?? context.currentLocale;
    final theme = Theme.of(context);
    final entries = _buildEntries(locale);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showSearch)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              autofocus: widget.autofocusSearch,
              decoration: widget.searchDecoration ??
                  InputDecoration(
                    hintText: widget.searchHintText,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            tooltip: 'Clear search',
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          ),
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
        Expanded(
          child: entries.isEmpty
              ? (widget.emptyBuilder?.call(context) ??
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'No countries found',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ))
              : ListView.builder(
                  controller: widget.scrollController,
                  itemCount: entries.length,
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return switch (entry) {
                      _SectionHeaderEntry(:final title) => Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                          child: Text(
                            title,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      _CountryEntry(:final country) => () {
                          final isSelected =
                              widget.selectedCountry?.alpha2 == country.alpha2;
                          if (widget.itemBuilder != null) {
                            return InkWell(
                              onTap: () => widget.onSelected(country),
                              child: widget.itemBuilder!(
                                context,
                                country,
                                isSelected,
                              ),
                            );
                          }
                          return _buildDefaultItem(
                            context,
                            country,
                            locale,
                            isSelected,
                          );
                        }(),
                    };
                  },
                ),
        ),
      ],
    );
  }
}

/// Presents a searchable [CountryPicker] inside a modal bottom sheet and
/// returns the selected [Country], or `null` if dismissed.
Future<Country?> showCountryPickerBottomSheet({
  required BuildContext context,
  Iterable<Country> selectableCountries = Countries.values,
  Iterable<Country> favoriteCountries = const [],
  Iterable<Country> excludedCountries = const [],
  Country? selectedCountry,
  String? title,
  bool sortByName = true,
  bool showSearch = true,
  bool autofocusSearch = false,
  String searchHintText = 'Search country, code, or dial code',
  String? favoriteSectionTitle = 'Popular',
  String? allSectionTitle = 'All countries',
  bool showFlag = true,
  bool showCallingCode = false,
  bool showCurrencyCode = false,
  bool showAlpha2 = false,
  CountryPickerItemBuilder? itemBuilder,
  WidgetBuilder? emptyBuilder,
  Locale? locale,
  double initialChildSize = 0.75,
  double minChildSize = 0.4,
  double maxChildSize = 0.95,
}) {
  return showModalBottomSheet<Country>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: initialChildSize,
        minChildSize: minChildSize,
        maxChildSize: maxChildSize,
        builder: (context, scrollController) {
          return Column(
            children: [
              if (title != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
              Expanded(
                child: CountryPicker(
                  selectableCountries: selectableCountries,
                  favoriteCountries: favoriteCountries,
                  excludedCountries: excludedCountries,
                  selectedCountry: selectedCountry,
                  sortByName: sortByName,
                  showSearch: showSearch,
                  autofocusSearch: autofocusSearch,
                  searchHintText: searchHintText,
                  favoriteSectionTitle: favoriteSectionTitle,
                  allSectionTitle: allSectionTitle,
                  showFlag: showFlag,
                  showCallingCode: showCallingCode,
                  showCurrencyCode: showCurrencyCode,
                  showAlpha2: showAlpha2,
                  itemBuilder: itemBuilder,
                  emptyBuilder: emptyBuilder,
                  scrollController: scrollController,
                  locale: locale,
                  onSelected: (country) =>
                      Navigator.of(sheetContext).pop(country),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

/// Presents a searchable [CountryPicker] inside a responsive [Dialog] and
/// returns the selected [Country], or `null` if dismissed.
Future<Country?> showCountryPickerDialog({
  required BuildContext context,
  Iterable<Country> selectableCountries = Countries.values,
  Iterable<Country> favoriteCountries = const [],
  Iterable<Country> excludedCountries = const [],
  Country? selectedCountry,
  String? title = 'Select country',
  bool sortByName = true,
  bool showSearch = true,
  bool autofocusSearch = false,
  String searchHintText = 'Search country, code, or dial code',
  String? favoriteSectionTitle = 'Popular',
  String? allSectionTitle = 'All countries',
  bool showFlag = true,
  bool showCallingCode = false,
  bool showCurrencyCode = false,
  bool showAlpha2 = false,
  CountryPickerItemBuilder? itemBuilder,
  WidgetBuilder? emptyBuilder,
  Locale? locale,
  double maxWidth = 480,
  double maxHeight = 600,
}) {
  return showDialog<Country>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth,
            maxHeight: maxHeight,
          ),
          child: Column(
            children: [
              if (title != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: Theme.of(dialogContext).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: MaterialLocalizations.of(dialogContext)
                            .closeButtonTooltip,
                        onPressed: () => Navigator.of(dialogContext).pop(),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: CountryPicker(
                  selectableCountries: selectableCountries,
                  favoriteCountries: favoriteCountries,
                  excludedCountries: excludedCountries,
                  selectedCountry: selectedCountry,
                  sortByName: sortByName,
                  showSearch: showSearch,
                  autofocusSearch: autofocusSearch,
                  searchHintText: searchHintText,
                  favoriteSectionTitle: favoriteSectionTitle,
                  allSectionTitle: allSectionTitle,
                  showFlag: showFlag,
                  showCallingCode: showCallingCode,
                  showCurrencyCode: showCurrencyCode,
                  showAlpha2: showAlpha2,
                  itemBuilder: itemBuilder,
                  emptyBuilder: emptyBuilder,
                  locale: locale,
                  onSelected: (country) =>
                      Navigator.of(dialogContext).pop(country),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
