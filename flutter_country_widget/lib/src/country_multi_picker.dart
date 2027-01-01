import 'package:flutter/material.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_chip.dart';
import 'country_flag.dart';

/// A searchable multi-select country picker supporting pinned favorites,
/// selected country chips, optional selection limits, and select-all / clear
/// actions.
class CountryMultiPicker extends StatefulWidget {
  /// Creates a [CountryMultiPicker].
  const CountryMultiPicker({
    super.key,
    this.selectableCountries = Countries.values,
    this.favoriteCountries = const [],
    this.excludedCountries = const [],
    this.initialSelectedCountries = const [],
    this.onSelectionChanged,
    this.onConfirm,
    this.maxSelections,
    this.sortByName = true,
    this.showSearch = true,
    this.showSelectedChips = true,
    this.showSelectAllActions = true,
    this.showFlag = true,
    this.showCallingCode = false,
    this.showCurrencyCode = false,
    this.searchHintText = 'Search country, code, or dial code',
    this.confirmButtonText = 'Done',
    this.clearAllText = 'Clear',
    this.selectAllText = 'Select all',
    this.scrollController,
    this.locale,
  });

  /// Pool of selectable countries.
  final Iterable<Country> selectableCountries;

  /// Countries pinned at the top of the list when no search query is active.
  final Iterable<Country> favoriteCountries;

  /// Countries excluded from selection.
  final Iterable<Country> excludedCountries;

  /// Initially selected countries.
  final Iterable<Country> initialSelectedCountries;

  /// Called immediately whenever the selection changes.
  final ValueChanged<List<Country>>? onSelectionChanged;

  /// Called when the user taps the confirm action button. When non-null, a
  /// confirm footer bar is displayed.
  final ValueChanged<List<Country>>? onConfirm;

  /// Optional maximum number of selectable countries.
  final int? maxSelections;

  /// Whether to sort countries alphabetically by localized short name.
  final bool sortByName;

  /// Whether to display the search input.
  final bool showSearch;

  /// Whether to display a horizontal chip strip of selected countries.
  final bool showSelectedChips;

  /// Whether to show Select All / Clear action buttons.
  final bool showSelectAllActions;

  /// Whether to render [CountryFlag] on each row.
  final bool showFlag;

  /// Whether to show dial codes on each row.
  final bool showCallingCode;

  /// Whether to show currency codes on each row.
  final bool showCurrencyCode;

  /// Search field placeholder text.
  final String searchHintText;

  /// Label for the confirm button when [onConfirm] is provided.
  final String confirmButtonText;

  /// Label for the clear-selection action.
  final String clearAllText;

  /// Label for the select-all action.
  final String selectAllText;

  /// Optional [ScrollController] for bottom-sheet integration.
  final ScrollController? scrollController;

  /// Optional [Locale] override.
  final Locale? locale;

  @override
  State<CountryMultiPicker> createState() => _CountryMultiPickerState();
}

class _CountryMultiPickerState extends State<CountryMultiPicker> {
  final TextEditingController _searchController = TextEditingController();
  late final Set<String> _selectedAlpha2;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _selectedAlpha2 = {
      for (final country in widget.initialSelectedCountries) country.alpha2,
    };
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Country> _resolveSelectable(Locale locale) {
    var list = widget.selectableCountries.exclude(widget.excludedCountries);
    if (widget.sortByName) {
      list = list.sortedByName(locale);
    }
    if (widget.favoriteCountries.isNotEmpty) {
      list = list.prioritize(widget.favoriteCountries);
    }
    return list;
  }

  List<Country> _selectedCountries(List<Country> allCountries) {
    return [
      for (final country in allCountries)
        if (_selectedAlpha2.contains(country.alpha2)) country,
    ];
  }

  void _toggle(Country country, List<Country> allCountries) {
    final alreadySelected = _selectedAlpha2.contains(country.alpha2);
    if (!alreadySelected &&
        widget.maxSelections != null &&
        _selectedAlpha2.length >= widget.maxSelections!) {
      return;
    }
    setState(() {
      if (alreadySelected) {
        _selectedAlpha2.remove(country.alpha2);
      } else {
        _selectedAlpha2.add(country.alpha2);
      }
    });
    widget.onSelectionChanged?.call(_selectedCountries(allCountries));
  }

  @override
  Widget build(BuildContext context) {
    final locale = widget.locale ?? context.currentLocale;
    final theme = Theme.of(context);
    final allCountries = _resolveSelectable(locale);
    final visibleCountries = _query.trim().isEmpty
        ? allCountries
        : allCountries.search(_query, locale: locale);
    final selectedList = _selectedCountries(allCountries);
    final limitReached = widget.maxSelections != null &&
        _selectedAlpha2.length >= widget.maxSelections!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showSearch)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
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
        if (widget.showSelectAllActions)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  widget.maxSelections != null
                      ? '${selectedList.length} / ${widget.maxSelections} selected'
                      : '${selectedList.length} selected',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                if (widget.maxSelections == null)
                  TextButton(
                    onPressed: visibleCountries.isEmpty
                        ? null
                        : () {
                            setState(() {
                              for (final country in visibleCountries) {
                                _selectedAlpha2.add(country.alpha2);
                              }
                            });
                            widget.onSelectionChanged
                                ?.call(_selectedCountries(allCountries));
                          },
                    child: Text(widget.selectAllText),
                  ),
                TextButton(
                  onPressed: _selectedAlpha2.isEmpty
                      ? null
                      : () {
                          setState(_selectedAlpha2.clear);
                          widget.onSelectionChanged?.call(const []);
                        },
                  child: Text(widget.clearAllText),
                ),
              ],
            ),
          ),
        if (widget.showSelectedChips && selectedList.isNotEmpty)
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: selectedList.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final country = selectedList[index];
                return CountryChip(
                  country: country,
                  showFlag: widget.showFlag,
                  locale: locale,
                  onDeleted: () => _toggle(country, allCountries),
                );
              },
            ),
          ),
        Expanded(
          child: visibleCountries.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'No countries found',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              : ListView.builder(
                  controller: widget.scrollController,
                  itemCount: visibleCountries.length,
                  itemBuilder: (context, index) {
                    final country = visibleCountries[index];
                    final isSelected =
                        _selectedAlpha2.contains(country.alpha2);
                    final isDisabled = !isSelected && limitReached;
                    final subtitleParts = <String>[
                      if (widget.showCallingCode) country.dialCode,
                      if (widget.showCurrencyCode) country.currencyCode,
                    ];

                    return CheckboxListTile(
                      value: isSelected,
                      enabled: !isDisabled,
                      secondary: widget.showFlag
                          ? CountryFlag(country: country, size: 24)
                          : null,
                      title:
                          Text(country.isoLocalizedShortNameOrDefault(locale)),
                      subtitle: subtitleParts.isEmpty
                          ? null
                          : Text(subtitleParts.join(' · ')),
                      onChanged: isDisabled
                          ? null
                          : (_) => _toggle(country, allCountries),
                    );
                  },
                ),
        ),
        if (widget.onConfirm != null)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () =>
                      widget.onConfirm!(_selectedCountries(allCountries)),
                  child: Text(widget.confirmButtonText),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Presents a [CountryMultiPicker] inside a modal bottom sheet and returns the
/// confirmed list of selected countries, or `null` if dismissed.
Future<List<Country>?> showCountryMultiPickerBottomSheet({
  required BuildContext context,
  Iterable<Country> selectableCountries = Countries.values,
  Iterable<Country> favoriteCountries = const [],
  Iterable<Country> excludedCountries = const [],
  Iterable<Country> initialSelectedCountries = const [],
  String? title,
  int? maxSelections,
  bool sortByName = true,
  bool showSearch = true,
  bool showSelectedChips = true,
  bool showSelectAllActions = true,
  bool showFlag = true,
  bool showCallingCode = false,
  bool showCurrencyCode = false,
  String searchHintText = 'Search country, code, or dial code',
  String confirmButtonText = 'Done',
  Locale? locale,
  double initialChildSize = 0.8,
  double minChildSize = 0.45,
  double maxChildSize = 0.95,
}) {
  return showModalBottomSheet<List<Country>>(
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
                child: CountryMultiPicker(
                  selectableCountries: selectableCountries,
                  favoriteCountries: favoriteCountries,
                  excludedCountries: excludedCountries,
                  initialSelectedCountries: initialSelectedCountries,
                  maxSelections: maxSelections,
                  sortByName: sortByName,
                  showSearch: showSearch,
                  showSelectedChips: showSelectedChips,
                  showSelectAllActions: showSelectAllActions,
                  showFlag: showFlag,
                  showCallingCode: showCallingCode,
                  showCurrencyCode: showCurrencyCode,
                  searchHintText: searchHintText,
                  confirmButtonText: confirmButtonText,
                  scrollController: scrollController,
                  locale: locale,
                  onConfirm: (selected) =>
                      Navigator.of(sheetContext).pop(selected),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

/// Presents a [CountryMultiPicker] inside a responsive [Dialog] and returns the
/// confirmed list of selected countries, or `null` if dismissed.
Future<List<Country>?> showCountryMultiPickerDialog({
  required BuildContext context,
  Iterable<Country> selectableCountries = Countries.values,
  Iterable<Country> favoriteCountries = const [],
  Iterable<Country> excludedCountries = const [],
  Iterable<Country> initialSelectedCountries = const [],
  String? title = 'Select countries',
  int? maxSelections,
  bool sortByName = true,
  bool showSearch = true,
  bool showSelectedChips = true,
  bool showSelectAllActions = true,
  bool showFlag = true,
  bool showCallingCode = false,
  bool showCurrencyCode = false,
  String searchHintText = 'Search country, code, or dial code',
  String confirmButtonText = 'Done',
  Locale? locale,
  double maxWidth = 480,
  double maxHeight = 620,
}) {
  return showDialog<List<Country>>(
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
                child: CountryMultiPicker(
                  selectableCountries: selectableCountries,
                  favoriteCountries: favoriteCountries,
                  excludedCountries: excludedCountries,
                  initialSelectedCountries: initialSelectedCountries,
                  maxSelections: maxSelections,
                  sortByName: sortByName,
                  showSearch: showSearch,
                  showSelectedChips: showSelectedChips,
                  showSelectAllActions: showSelectAllActions,
                  showFlag: showFlag,
                  showCallingCode: showCallingCode,
                  showCurrencyCode: showCurrencyCode,
                  searchHintText: searchHintText,
                  confirmButtonText: confirmButtonText,
                  locale: locale,
                  onConfirm: (selected) =>
                      Navigator.of(dialogContext).pop(selected),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
