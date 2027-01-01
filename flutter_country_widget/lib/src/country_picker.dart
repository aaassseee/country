import 'package:flutter/material.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_flag.dart';
import 'country_widget_theme.dart';

/// A searchable, high-performance country picker widget that can be embedded
/// directly or presented via [showCountryPickerBottomSheet] /
/// [showCountryPickerDialog].
///
/// Supports granular builders (`itemBuilder`, `titleBuilder`,
/// `subtitleBuilder`, `trailingBuilder`, `flagBuilder`, `searchFieldBuilder`,
/// `sectionHeaderBuilder`, `emptyBuilder`, `separatorBuilder`), custom
/// filtering/sorting (`filterMatcher`, `comparator`), `header`/`footer` slots,
/// and global defaults via [CountryWidgetTheme].
class CountryPicker extends StatefulWidget {
  /// Creates a searchable [CountryPicker].
  const CountryPicker({
    super.key,
    required this.onSelected,
    this.selectableCountries = Countries.values,
    this.favoriteCountries,
    this.excludedCountries,
    this.selectedCountry,
    this.sortByName = true,
    this.comparator,
    this.filterMatcher,
    this.showSearch = true,
    this.autofocusSearch = false,
    this.searchController,
    this.searchFocusNode,
    this.onSearchChanged,
    this.searchHintText,
    this.searchDecoration,
    this.searchFieldBuilder,
    this.searchPadding,
    this.searchTextStyle,
    this.clearSearchTooltip = 'Clear search',
    this.header,
    this.footer,
    this.favoriteSectionTitle,
    this.allSectionTitle,
    this.showSectionHeaders = true,
    this.sectionHeaderStyle,
    this.sectionHeaderBuilder,
    this.showFlag = true,
    this.flagSize,
    this.flagShape,
    this.flagBuilder,
    this.showCallingCode = false,
    this.showCurrencyCode = false,
    this.showAlpha2 = false,
    this.itemBuilder,
    this.titleBuilder,
    this.subtitleBuilder,
    this.trailingBuilder,
    this.itemTitleStyle,
    this.itemSubtitleStyle,
    this.itemTrailingStyle,
    this.selectedIcon,
    this.selectedTileColor,
    this.tileColor,
    this.itemContentPadding,
    this.dense,
    this.visualDensity,
    this.separatorBuilder,
    this.listPadding,
    this.physics,
    this.shrinkWrap = false,
    this.emptyText,
    this.emptyBuilder,
    this.scrollController,
    this.locale,
  });

  /// Called when the user selects a country.
  final ValueChanged<Country> onSelected;

  /// Pool of selectable countries. Defaults to [Countries.values].
  final Iterable<Country> selectableCountries;

  /// Countries pinned at the top of the list when no search query is active.
  ///
  /// Falls back to [CountryWidgetTheme.favoriteCountries].
  final Iterable<Country>? favoriteCountries;

  /// Countries excluded from selection.
  ///
  /// Falls back to [CountryWidgetTheme.excludedCountries].
  final Iterable<Country>? excludedCountries;

  /// Currently selected country, highlighted in the list.
  final Country? selectedCountry;

  /// Whether to sort countries alphabetically by localized short name when no
  /// [comparator] is provided.
  final bool sortByName;

  /// Custom country sort comparator overriding alphabetical sorting.
  final Comparator<Country>? comparator;

  /// Custom search predicate overriding [CountryExtension.matchesQuery].
  final CountryFilterMatcher? filterMatcher;

  /// Whether to display the search bar above the list.
  final bool showSearch;

  /// Whether the search input should request focus automatically.
  final bool autofocusSearch;

  /// Optional external [TextEditingController] for the search input.
  final TextEditingController? searchController;

  /// Optional [FocusNode] for the search input.
  final FocusNode? searchFocusNode;

  /// Called whenever the search query changes.
  final ValueChanged<String>? onSearchChanged;

  /// Placeholder text inside the search input.
  final String? searchHintText;

  /// Optional custom [InputDecoration] for the search input.
  final InputDecoration? searchDecoration;

  /// Builder completely replacing the default search input widget.
  final CountrySearchFieldBuilder? searchFieldBuilder;

  /// Outer padding around the default search input.
  final EdgeInsetsGeometry? searchPadding;

  /// Text style for the default search input.
  final TextStyle? searchTextStyle;

  /// Tooltip for the clear-search icon button.
  final String clearSearchTooltip;

  /// Optional widget rendered above the search bar and list.
  final Widget? header;

  /// Optional widget rendered pinned below the list.
  final Widget? footer;

  /// Section header shown above [favoriteCountries].
  final String? favoriteSectionTitle;

  /// Section header shown above the remaining countries when favorites exist.
  final String? allSectionTitle;

  /// Whether to display section headers when favorites are present.
  final bool showSectionHeaders;

  /// Text style for default section headers.
  final TextStyle? sectionHeaderStyle;

  /// Custom builder for section header widgets.
  final CountrySectionHeaderBuilder? sectionHeaderBuilder;

  /// Whether to render [CountryFlag] in the default row layout.
  final bool showFlag;

  /// Size of the flag in default rows.
  final double? flagSize;

  /// Shape of the flag in default rows.
  final CountryFlagShape? flagShape;

  /// Custom flag widget builder (e.g. SVG or asset flags).
  final CountryFlagBuilder? flagBuilder;

  /// Whether to show the international dial code (e.g. `+852`) in default rows.
  final bool showCallingCode;

  /// Whether to show the ISO 4217 currency code in default rows.
  final bool showCurrencyCode;

  /// Whether to show the ISO 3166-1 alpha-2 code in default rows.
  final bool showAlpha2;

  /// Full row builder replacing the default [ListTile].
  final CountryPickerItemBuilder? itemBuilder;

  /// Custom title builder for default rows.
  final CountryWidgetBuilder? titleBuilder;

  /// Optional subtitle builder for default rows.
  final CountryWidgetBuilder? subtitleBuilder;

  /// Custom trailing widget builder for default rows.
  final CountryPickerItemBuilder? trailingBuilder;

  /// Text style for default row titles.
  final TextStyle? itemTitleStyle;

  /// Text style for default row subtitles.
  final TextStyle? itemSubtitleStyle;

  /// Text style for default row trailing metadata.
  final TextStyle? itemTrailingStyle;

  /// Custom checkmark widget shown for the selected row.
  final Widget? selectedIcon;

  /// Background color for the selected row.
  final Color? selectedTileColor;

  /// Background color for unselected rows.
  final Color? tileColor;

  /// Content padding for default [ListTile] rows.
  final EdgeInsetsGeometry? itemContentPadding;

  /// Whether default [ListTile] rows are dense.
  final bool? dense;

  /// Visual density for default [ListTile] rows.
  final VisualDensity? visualDensity;

  /// Optional separator builder between list entries.
  final IndexedWidgetBuilder? separatorBuilder;

  /// Padding around the scrollable list.
  final EdgeInsetsGeometry? listPadding;

  /// Scroll physics for the list.
  final ScrollPhysics? physics;

  /// Whether the list should shrink-wrap its contents.
  final bool shrinkWrap;

  /// Simple text override for the empty search state.
  final String? emptyText;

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
  TextEditingController? _internalController;
  String _query = '';

  TextEditingController get _effectiveSearchController =>
      widget.searchController ?? _internalController!;

  @override
  void initState() {
    super.initState();
    if (widget.searchController == null) {
      _internalController = TextEditingController();
    } else {
      _query = widget.searchController!.text;
    }
  }

  @override
  void didUpdateWidget(covariant CountryPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchController != oldWidget.searchController) {
      if (oldWidget.searchController == null) {
        _internalController?.dispose();
        _internalController = null;
      }
      if (widget.searchController == null) {
        _internalController = TextEditingController(text: _query);
      } else {
        _query = widget.searchController!.text;
      }
    }
  }

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  void _updateQuery(String value) {
    if (_query != value) {
      setState(() => _query = value);
    }
    widget.onSearchChanged?.call(value);
  }

  void _clearQuery() {
    _effectiveSearchController.clear();
    _updateQuery('');
  }

  List<_PickerEntry> _buildEntries(
    Locale locale,
    CountryWidgetTheme? countryTheme,
  ) {
    final excluded =
        widget.excludedCountries ?? countryTheme?.excludedCountries ?? const [];
    final favoritesPool =
        widget.favoriteCountries ?? countryTheme?.favoriteCountries ?? const [];
    final comparator = widget.comparator ?? countryTheme?.comparator;
    final matcher = widget.filterMatcher ?? countryTheme?.filterMatcher;

    var base = widget.selectableCountries.exclude(excluded);
    if (comparator != null) {
      base = List<Country>.of(base)..sort(comparator);
    } else if (widget.sortByName) {
      base = base.sortedByName(locale);
    }

    if (_query.trim().isNotEmpty) {
      final matches = matcher != null
          ? base.where((c) => matcher(c, _query, locale)).toList()
          : base.search(_query, locale: locale);
      return [for (final country in matches) _CountryEntry(country)];
    }

    final availableAlpha2 = {for (final c in base) c.alpha2};
    final favSet = <String>{};
    final favorites = <Country>[];
    for (final fav in favoritesPool) {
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

    final favTitle = widget.favoriteSectionTitle ??
        countryTheme?.favoriteSectionTitle ??
        'Popular';
    final allTitle = widget.allSectionTitle ??
        countryTheme?.allSectionTitle ??
        'All countries';

    return [
      if (widget.showSectionHeaders && favTitle.isNotEmpty)
        _SectionHeaderEntry(favTitle),
      for (final country in favorites) _CountryEntry(country),
      if (remaining.isNotEmpty &&
          widget.showSectionHeaders &&
          allTitle.isNotEmpty)
        _SectionHeaderEntry(allTitle),
      for (final country in remaining) _CountryEntry(country),
    ];
  }

  Widget _buildDefaultItem(
    BuildContext context,
    Country country,
    Locale locale,
    bool isSelected,
    CountryWidgetTheme? countryTheme,
  ) {
    final theme = Theme.of(context);
    final trailingParts = <String>[
      if (widget.showAlpha2) country.alpha2,
      if (widget.showCurrencyCode) country.currencyCode,
      if (widget.showCallingCode) country.dialCode,
    ];

    final trailingStyle = widget.itemTrailingStyle ??
        countryTheme?.itemTrailingStyle ??
        theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        );
    final effectiveSelectedIcon = widget.selectedIcon ??
        countryTheme?.selectedIcon ??
        Icon(Icons.check, color: theme.colorScheme.primary);

    final Widget? trailingWidget = widget.trailingBuilder != null
        ? widget.trailingBuilder!(context, country, isSelected)
        : (trailingParts.isEmpty && !isSelected)
            ? null
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (trailingParts.isNotEmpty)
                    Text(
                      trailingParts.join(' · '),
                      style: trailingStyle,
                    ),
                  if (isSelected) ...[
                    if (trailingParts.isNotEmpty) const SizedBox(width: 8),
                    effectiveSelectedIcon,
                  ],
                ],
              );

    return ListTile(
      leading: widget.showFlag
          ? CountryFlag(
              country: country,
              size: widget.flagSize,
              shape: widget.flagShape,
              builder: widget.flagBuilder,
            )
          : null,
      title: widget.titleBuilder != null
          ? widget.titleBuilder!(context, country)
          : Text(
              country.isoLocalizedShortNameOrDefault(locale),
              style: widget.itemTitleStyle ?? countryTheme?.itemTitleStyle,
            ),
      subtitle: widget.subtitleBuilder != null
          ? DefaultTextStyle.merge(
              style:
                  widget.itemSubtitleStyle ?? countryTheme?.itemSubtitleStyle,
              child: widget.subtitleBuilder!(context, country),
            )
          : null,
      trailing: trailingWidget,
      selected: isSelected,
      selectedTileColor:
          widget.selectedTileColor ?? countryTheme?.selectedTileColor,
      tileColor: widget.tileColor ?? countryTheme?.tileColor,
      contentPadding:
          widget.itemContentPadding ?? countryTheme?.itemContentPadding,
      dense: widget.dense,
      visualDensity: widget.visualDensity,
      onTap: () => widget.onSelected(country),
    );
  }

  Widget _buildEntry(
    BuildContext context,
    _PickerEntry entry,
    Locale locale,
    CountryWidgetTheme? countryTheme,
  ) {
    final theme = Theme.of(context);
    return switch (entry) {
      _SectionHeaderEntry(:final title) => () {
          final headerBuilder =
              widget.sectionHeaderBuilder ?? countryTheme?.sectionHeaderBuilder;
          if (headerBuilder != null) {
            return headerBuilder(context, title);
          }
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              title,
              style: widget.sectionHeaderStyle ??
                  countryTheme?.sectionHeaderStyle ??
                  theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          );
        }(),
      _CountryEntry(:final country) => () {
          final isSelected = widget.selectedCountry?.alpha2 == country.alpha2;
          if (widget.itemBuilder != null) {
            return InkWell(
              onTap: () => widget.onSelected(country),
              child: widget.itemBuilder!(context, country, isSelected),
            );
          }
          return _buildDefaultItem(
            context,
            country,
            locale,
            isSelected,
            countryTheme,
          );
        }(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final countryTheme = CountryWidgetTheme.maybeOf(context);
    final locale = widget.locale ?? context.currentLocale;
    final theme = Theme.of(context);
    final entries = _buildEntries(locale, countryTheme);

    final effectiveSearchBuilder =
        widget.searchFieldBuilder ?? countryTheme?.searchFieldBuilder;
    final effectiveSearchPadding = widget.searchPadding ??
        countryTheme?.searchPadding ??
        const EdgeInsets.fromLTRB(16, 8, 16, 8);
    final effectiveSearchHint = widget.searchHintText ??
        countryTheme?.searchHintText ??
        'Search country, code, or dial code';
    final effectiveEmptyBuilder =
        widget.emptyBuilder ?? countryTheme?.emptyBuilder;
    final effectiveEmptyText = widget.emptyText ??
        countryTheme?.emptyResultsText ??
        'No countries found';

    final Widget listWidget;
    if (entries.isEmpty) {
      listWidget = effectiveEmptyBuilder?.call(context) ??
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                effectiveEmptyText,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          );
    } else if (widget.separatorBuilder != null) {
      listWidget = ListView.separated(
        controller: widget.scrollController,
        padding: widget.listPadding,
        physics: widget.physics,
        shrinkWrap: widget.shrinkWrap,
        itemCount: entries.length,
        separatorBuilder: widget.separatorBuilder!,
        itemBuilder: (context, index) =>
            _buildEntry(context, entries[index], locale, countryTheme),
      );
    } else {
      listWidget = ListView.builder(
        controller: widget.scrollController,
        padding: widget.listPadding,
        physics: widget.physics,
        shrinkWrap: widget.shrinkWrap,
        itemCount: entries.length,
        itemBuilder: (context, index) =>
            _buildEntry(context, entries[index], locale, countryTheme),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.header != null) widget.header!,
        if (widget.showSearch)
          effectiveSearchBuilder != null
              ? effectiveSearchBuilder(
                  context,
                  _effectiveSearchController,
                  _updateQuery,
                  _clearQuery,
                )
              : Padding(
                  padding: effectiveSearchPadding,
                  child: TextField(
                    controller: _effectiveSearchController,
                    focusNode: widget.searchFocusNode,
                    autofocus: widget.autofocusSearch,
                    style:
                        widget.searchTextStyle ?? countryTheme?.searchTextStyle,
                    decoration: (widget.searchDecoration ??
                            countryTheme?.searchDecoration ??
                            const InputDecoration(
                              prefixIcon: Icon(Icons.search),
                              border: OutlineInputBorder(),
                              isDense: true,
                            ))
                        .copyWith(
                      hintText: (widget.searchDecoration ??
                                  countryTheme?.searchDecoration)
                              ?.hintText ??
                          effectiveSearchHint,
                      suffixIcon: (widget.searchDecoration ??
                                  countryTheme?.searchDecoration)
                              ?.suffixIcon ??
                          (_query.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear),
                                  tooltip: widget.clearSearchTooltip,
                                  onPressed: _clearQuery,
                                )),
                    ),
                    onChanged: _updateQuery,
                  ),
                ),
        if (widget.shrinkWrap) listWidget else Expanded(child: listWidget),
        if (widget.footer != null) widget.footer!,
      ],
    );
  }
}

/// Presents a searchable [CountryPicker] inside a modal bottom sheet and
/// returns the selected [Country], or `null` if dismissed.
Future<Country?> showCountryPickerBottomSheet({
  required BuildContext context,
  Iterable<Country> selectableCountries = Countries.values,
  Iterable<Country>? favoriteCountries,
  Iterable<Country>? excludedCountries,
  Country? selectedCountry,
  String? title,
  Widget? titleWidget,
  TextStyle? titleStyle,
  EdgeInsetsGeometry titlePadding = const EdgeInsets.fromLTRB(16, 0, 16, 8),
  bool sortByName = true,
  Comparator<Country>? comparator,
  CountryFilterMatcher? filterMatcher,
  bool showSearch = true,
  bool autofocusSearch = false,
  String? searchHintText,
  InputDecoration? searchDecoration,
  CountrySearchFieldBuilder? searchFieldBuilder,
  EdgeInsetsGeometry? searchPadding,
  Widget? header,
  Widget? footer,
  String? favoriteSectionTitle,
  String? allSectionTitle,
  bool showSectionHeaders = true,
  TextStyle? sectionHeaderStyle,
  CountrySectionHeaderBuilder? sectionHeaderBuilder,
  bool showFlag = true,
  double? flagSize,
  CountryFlagShape? flagShape,
  CountryFlagBuilder? flagBuilder,
  bool showCallingCode = false,
  bool showCurrencyCode = false,
  bool showAlpha2 = false,
  CountryPickerItemBuilder? itemBuilder,
  CountryWidgetBuilder? titleBuilder,
  CountryWidgetBuilder? subtitleBuilder,
  CountryPickerItemBuilder? trailingBuilder,
  TextStyle? itemTitleStyle,
  TextStyle? itemSubtitleStyle,
  TextStyle? itemTrailingStyle,
  Widget? selectedIcon,
  Color? selectedTileColor,
  Color? tileColor,
  EdgeInsetsGeometry? itemContentPadding,
  IndexedWidgetBuilder? separatorBuilder,
  String? emptyText,
  WidgetBuilder? emptyBuilder,
  Locale? locale,
  Color? backgroundColor,
  Color? barrierColor,
  double? elevation,
  ShapeBorder? shape,
  Clip? clipBehavior,
  bool isDismissible = true,
  bool enableDrag = true,
  bool? showDragHandle,
  bool useRootNavigator = false,
  double initialChildSize = 0.75,
  double minChildSize = 0.4,
  double maxChildSize = 0.95,
}) {
  final countryTheme = CountryWidgetTheme.maybeOf(context);
  return showModalBottomSheet<Country>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    showDragHandle: showDragHandle ?? countryTheme?.showDragHandle ?? true,
    backgroundColor: backgroundColor ?? countryTheme?.pickerBackgroundColor,
    barrierColor: barrierColor,
    elevation: elevation,
    shape: shape ?? countryTheme?.pickerShape,
    clipBehavior: clipBehavior,
    useRootNavigator: useRootNavigator,
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: initialChildSize,
        minChildSize: minChildSize,
        maxChildSize: maxChildSize,
        builder: (context, scrollController) {
          return Column(
            children: [
              if (titleWidget != null)
                Padding(padding: titlePadding, child: titleWidget)
              else if (title != null)
                Padding(
                  padding: titlePadding,
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      title,
                      style: titleStyle ??
                          countryTheme?.pickerTitleStyle ??
                          Theme.of(context).textTheme.titleLarge,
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
                  comparator: comparator,
                  filterMatcher: filterMatcher,
                  showSearch: showSearch,
                  autofocusSearch: autofocusSearch,
                  searchHintText: searchHintText,
                  searchDecoration: searchDecoration,
                  searchFieldBuilder: searchFieldBuilder,
                  searchPadding: searchPadding,
                  header: header,
                  footer: footer,
                  favoriteSectionTitle: favoriteSectionTitle,
                  allSectionTitle: allSectionTitle,
                  showSectionHeaders: showSectionHeaders,
                  sectionHeaderStyle: sectionHeaderStyle,
                  sectionHeaderBuilder: sectionHeaderBuilder,
                  showFlag: showFlag,
                  flagSize: flagSize,
                  flagShape: flagShape,
                  flagBuilder: flagBuilder,
                  showCallingCode: showCallingCode,
                  showCurrencyCode: showCurrencyCode,
                  showAlpha2: showAlpha2,
                  itemBuilder: itemBuilder,
                  titleBuilder: titleBuilder,
                  subtitleBuilder: subtitleBuilder,
                  trailingBuilder: trailingBuilder,
                  itemTitleStyle: itemTitleStyle,
                  itemSubtitleStyle: itemSubtitleStyle,
                  itemTrailingStyle: itemTrailingStyle,
                  selectedIcon: selectedIcon,
                  selectedTileColor: selectedTileColor,
                  tileColor: tileColor,
                  itemContentPadding: itemContentPadding,
                  separatorBuilder: separatorBuilder,
                  emptyText: emptyText,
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
  Iterable<Country>? favoriteCountries,
  Iterable<Country>? excludedCountries,
  Country? selectedCountry,
  String? title = 'Select country',
  Widget? titleWidget,
  TextStyle? titleStyle,
  bool showCloseButton = true,
  Widget? closeIcon,
  bool sortByName = true,
  Comparator<Country>? comparator,
  CountryFilterMatcher? filterMatcher,
  bool showSearch = true,
  bool autofocusSearch = false,
  String? searchHintText,
  InputDecoration? searchDecoration,
  CountrySearchFieldBuilder? searchFieldBuilder,
  EdgeInsetsGeometry? searchPadding,
  Widget? header,
  Widget? footer,
  String? favoriteSectionTitle,
  String? allSectionTitle,
  bool showSectionHeaders = true,
  TextStyle? sectionHeaderStyle,
  CountrySectionHeaderBuilder? sectionHeaderBuilder,
  bool showFlag = true,
  double? flagSize,
  CountryFlagShape? flagShape,
  CountryFlagBuilder? flagBuilder,
  bool showCallingCode = false,
  bool showCurrencyCode = false,
  bool showAlpha2 = false,
  CountryPickerItemBuilder? itemBuilder,
  CountryWidgetBuilder? titleBuilder,
  CountryWidgetBuilder? subtitleBuilder,
  CountryPickerItemBuilder? trailingBuilder,
  TextStyle? itemTitleStyle,
  TextStyle? itemSubtitleStyle,
  TextStyle? itemTrailingStyle,
  Widget? selectedIcon,
  Color? selectedTileColor,
  Color? tileColor,
  EdgeInsetsGeometry? itemContentPadding,
  IndexedWidgetBuilder? separatorBuilder,
  String? emptyText,
  WidgetBuilder? emptyBuilder,
  Locale? locale,
  Color? backgroundColor,
  Color? barrierColor,
  bool barrierDismissible = true,
  double? elevation,
  ShapeBorder? shape,
  EdgeInsets? insetPadding,
  bool useRootNavigator = true,
  double maxWidth = 480,
  double maxHeight = 600,
}) {
  final countryTheme = CountryWidgetTheme.maybeOf(context);
  return showDialog<Country>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor,
    useRootNavigator: useRootNavigator,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: backgroundColor ?? countryTheme?.pickerBackgroundColor,
        elevation: elevation,
        shape: shape ?? countryTheme?.pickerShape,
        insetPadding: insetPadding,
        clipBehavior: Clip.antiAlias,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: maxWidth,
            maxHeight: maxHeight,
          ),
          child: Column(
            children: [
              if (titleWidget != null || title != null || showCloseButton)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: titleWidget ??
                            (title != null
                                ? Text(
                                    title,
                                    style: titleStyle ??
                                        countryTheme?.pickerTitleStyle ??
                                        Theme.of(dialogContext)
                                            .textTheme
                                            .titleLarge,
                                  )
                                : const SizedBox.shrink()),
                      ),
                      if (showCloseButton)
                        IconButton(
                          icon: closeIcon ?? const Icon(Icons.close),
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
                  comparator: comparator,
                  filterMatcher: filterMatcher,
                  showSearch: showSearch,
                  autofocusSearch: autofocusSearch,
                  searchHintText: searchHintText,
                  searchDecoration: searchDecoration,
                  searchFieldBuilder: searchFieldBuilder,
                  searchPadding: searchPadding,
                  header: header,
                  footer: footer,
                  favoriteSectionTitle: favoriteSectionTitle,
                  allSectionTitle: allSectionTitle,
                  showSectionHeaders: showSectionHeaders,
                  sectionHeaderStyle: sectionHeaderStyle,
                  sectionHeaderBuilder: sectionHeaderBuilder,
                  showFlag: showFlag,
                  flagSize: flagSize,
                  flagShape: flagShape,
                  flagBuilder: flagBuilder,
                  showCallingCode: showCallingCode,
                  showCurrencyCode: showCurrencyCode,
                  showAlpha2: showAlpha2,
                  itemBuilder: itemBuilder,
                  titleBuilder: titleBuilder,
                  subtitleBuilder: subtitleBuilder,
                  trailingBuilder: trailingBuilder,
                  itemTitleStyle: itemTitleStyle,
                  itemSubtitleStyle: itemSubtitleStyle,
                  itemTrailingStyle: itemTrailingStyle,
                  selectedIcon: selectedIcon,
                  selectedTileColor: selectedTileColor,
                  tileColor: tileColor,
                  itemContentPadding: itemContentPadding,
                  separatorBuilder: separatorBuilder,
                  emptyText: emptyText,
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
