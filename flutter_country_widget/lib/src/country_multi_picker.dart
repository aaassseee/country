import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_chip.dart';
import 'country_flag.dart';
import 'country_resolution_utils.dart';
import 'country_widget_theme.dart';

/// A searchable multi-select country picker supporting pinned favorites,
/// selected country chips, optional selection limits, custom row/chip/confirm
/// builders, and [CountryWidgetTheme] defaults.
class CountryMultiPicker extends StatefulWidget {
  /// Creates a [CountryMultiPicker].
  const CountryMultiPicker({
    super.key,
    this.selectableCountries = Countries.values,
    this.favoriteCountries,
    this.excludedCountries,
    this.initialSelectedCountries = const [],
    this.onSelectionChanged,
    this.onConfirm,
    this.maxSelections,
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
    this.showSelectedChips = true,
    this.selectedChipsHeight = kMinInteractiveDimension,
    this.chipBuilder,
    this.showSelectAllActions = true,
    this.selectionSummaryBuilder,
    this.showFlag = true,
    this.flagSize,
    this.flagShape,
    this.flagDisplayMode,
    this.flagBuilder,
    this.showCallingCode = false,
    this.showCurrencyCode = false,
    this.showAlpha2 = false,
    this.itemBuilder,
    this.titleBuilder,
    this.subtitleBuilder,
    this.itemTitleStyle,
    this.itemSubtitleStyle,
    this.activeColor,
    this.checkColor,
    this.checkboxShape,
    this.controlAffinity = ListTileControlAffinity.platform,
    this.itemContentPadding,
    this.separatorBuilder,
    this.listPadding,
    this.physics,
    this.shrinkWrap = false,
    this.emptyText,
    this.emptyBuilder,
    this.confirmButtonText,
    this.confirmButtonStyle,
    this.confirmButtonBuilder,
    this.clearAllText,
    this.selectAllText,
    this.scrollController,
    this.locale,
  }) : assert(
          maxSelections == null || maxSelections > 0,
          'maxSelections must be positive',
        );

  /// Pool of selectable countries.
  final Iterable<Country> selectableCountries;

  /// Countries pinned at the top of the list.
  final Iterable<Country>? favoriteCountries;

  /// Countries excluded from selection.
  final Iterable<Country>? excludedCountries;

  /// Initially selected countries.
  final Iterable<Country> initialSelectedCountries;

  /// Called immediately whenever the selection changes.
  final ValueChanged<List<Country>>? onSelectionChanged;

  /// Called when the user taps the confirm action button. When non-null, a
  /// confirm footer bar is displayed.
  final ValueChanged<List<Country>>? onConfirm;

  /// Optional maximum number of selectable countries.
  final int? maxSelections;

  /// Whether to sort countries alphabetically by localized short name when no
  /// [comparator] is provided.
  final bool sortByName;

  /// Custom country comparator overriding alphabetical sorting.
  final Comparator<Country>? comparator;

  /// Custom search predicate overriding [CountryExtension.matchesQuery].
  final CountryFilterMatcher? filterMatcher;

  /// Whether to display the search input.
  final bool showSearch;

  /// Whether the search input should request focus automatically.
  final bool autofocusSearch;

  /// Optional external [TextEditingController] for the search input.
  final TextEditingController? searchController;

  /// Optional [FocusNode] for the search input.
  final FocusNode? searchFocusNode;

  /// Called whenever the search query changes.
  final ValueChanged<String>? onSearchChanged;

  /// Search field placeholder text.
  final String? searchHintText;

  /// Optional custom [InputDecoration] for the search input.
  final InputDecoration? searchDecoration;

  /// Builder completely replacing the default search bar.
  final CountrySearchFieldBuilder? searchFieldBuilder;

  /// Outer padding around the default search bar.
  final EdgeInsetsGeometry? searchPadding;

  /// Text style for the default search input.
  final TextStyle? searchTextStyle;

  /// Tooltip for the clear-search icon button.
  final String clearSearchTooltip;

  /// Optional widget rendered above the search bar and list.
  final Widget? header;

  /// Optional widget rendered below the list (above the confirm button).
  final Widget? footer;

  /// Whether to display a horizontal chip strip of selected countries.
  final bool showSelectedChips;

  /// Height of the selected chips horizontal strip.
  final double selectedChipsHeight;

  /// Custom builder for each selected country chip.
  final CountryMultiPickerChipBuilder? chipBuilder;

  /// Whether to show Select All / Clear action buttons and summary counter.
  final bool showSelectAllActions;

  /// Custom builder for the selection summary text (e.g. `2 selected`).
  final CountryMultiPickerSummaryBuilder? selectionSummaryBuilder;

  /// Whether to render [CountryFlag] on each row.
  final bool showFlag;

  /// Size of the embedded [CountryFlag].
  final double? flagSize;

  /// Shape of the embedded [CountryFlag].
  final CountryFlagShape? flagShape;

  /// Display mode override for the embedded [CountryFlag].
  final CountryFlagDisplayMode? flagDisplayMode;

  /// Custom flag widget builder.
  final CountryFlagBuilder? flagBuilder;

  /// Whether to show dial codes on each row.
  final bool showCallingCode;

  /// Whether to show currency codes on each row.
  final bool showCurrencyCode;

  /// Whether to show ISO alpha-2 codes on each row.
  final bool showAlpha2;

  /// Full row builder replacing the default [CheckboxListTile].
  final CountryMultiPickerItemBuilder? itemBuilder;

  /// Custom title builder for default rows.
  final CountryWidgetBuilder? titleBuilder;

  /// Custom subtitle builder for default rows.
  final CountryWidgetBuilder? subtitleBuilder;

  /// Text style for default row titles.
  final TextStyle? itemTitleStyle;

  /// Text style for default row subtitles.
  final TextStyle? itemSubtitleStyle;

  /// Active color of the checkbox.
  final Color? activeColor;

  /// Check icon color inside the checkbox.
  final Color? checkColor;

  /// Shape of the checkbox.
  final OutlinedBorder? checkboxShape;

  /// Position of the checkbox relative to the label.
  final ListTileControlAffinity controlAffinity;

  /// Content padding for default rows.
  final EdgeInsetsGeometry? itemContentPadding;

  /// Optional separator builder between list rows.
  final IndexedWidgetBuilder? separatorBuilder;

  /// Padding around the scrollable list.
  final EdgeInsetsGeometry? listPadding;

  /// Scroll physics for the list.
  final ScrollPhysics? physics;

  /// Whether the list should shrink-wrap its contents.
  final bool shrinkWrap;

  /// Simple empty-state text override.
  final String? emptyText;

  /// Custom empty-state widget builder.
  final WidgetBuilder? emptyBuilder;

  /// Label for the confirm button when [onConfirm] is provided.
  final String? confirmButtonText;

  /// Style for the default confirm [FilledButton].
  final ButtonStyle? confirmButtonStyle;

  /// Builder completely replacing the default confirm button bar.
  final CountryMultiPickerConfirmBuilder? confirmButtonBuilder;

  /// Label for the clear-selection action.
  final String? clearAllText;

  /// Label for the select-all action.
  final String? selectAllText;

  /// Optional [ScrollController] for bottom-sheet integration.
  final ScrollController? scrollController;

  /// Optional [Locale] override.
  final Locale? locale;

  @override
  State<CountryMultiPicker> createState() => _CountryMultiPickerState();
}

class _CountryMultiPickerState extends State<CountryMultiPicker> {
  TextEditingController? _internalController;
  late final Set<String> _selectedAlpha2;
  String _query = '';

  List<Country> _allCountries = const [];
  List<Country> _visibleCountries = const [];
  List<Country> _selectedList = const [];
  Map<String, String> _labelCache = const {};

  Locale? _cachedLocale;
  List<String> _cachedSelectable = const [];
  List<String> _cachedExcluded = const [];
  List<String> _cachedFavorites = const [];
  Comparator<Country>? _cachedComparator;
  CountryFilterMatcher? _cachedFilterMatcher;
  bool _cacheValid = false;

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
    _selectedAlpha2 = {
      for (final country in widget.initialSelectedCountries) country.alpha2,
    };
    _effectiveSearchController.addListener(_handleSearchControllerChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncCountryCacheIfNeeded();
  }

  @override
  void didUpdateWidget(covariant CountryMultiPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    var queryChanged = false;
    if (widget.searchController != oldWidget.searchController) {
      (oldWidget.searchController ?? _internalController)
          ?.removeListener(_handleSearchControllerChanged);
      if (oldWidget.searchController == null) {
        _internalController?.dispose();
        _internalController = null;
      }
      if (widget.searchController == null) {
        _internalController = TextEditingController(text: _query);
      } else if (_query != widget.searchController!.text) {
        _query = widget.searchController!.text;
        queryChanged = true;
      }
      _effectiveSearchController.addListener(_handleSearchControllerChanged);
    }

    final forceRebuild = widget.sortByName != oldWidget.sortByName ||
        widget.maxSelections != oldWidget.maxSelections;

    final rebuilt = _syncCountryCacheIfNeeded(forceRebuild: forceRebuild);
    if (!rebuilt && queryChanged) {
      _recomputeVisibleCountries();
    }
  }

  @override
  void dispose() {
    _effectiveSearchController.removeListener(_handleSearchControllerChanged);
    _internalController?.dispose();
    super.dispose();
  }

  void _handleSearchControllerChanged() {
    final text = _effectiveSearchController.text;
    if (text != _query) {
      setState(() {
        _query = text;
        _recomputeVisibleCountries();
      });
    }
  }

  bool _syncCountryCacheIfNeeded({bool forceRebuild = false}) {
    final locale = widget.locale ?? context.currentLocale;
    final countryTheme = CountryWidgetTheme.maybeOf(context);
    final nextSelectable = snapshotAlpha2(widget.selectableCountries);
    final nextExcluded = snapshotAlpha2(
      widget.excludedCountries ?? countryTheme?.excludedCountries,
    );
    final nextFavorites = snapshotAlpha2(
      widget.favoriteCountries ?? countryTheme?.favoriteCountries,
    );
    final nextComparator = widget.comparator ?? countryTheme?.comparator;
    final nextFilterMatcher =
        widget.filterMatcher ?? countryTheme?.filterMatcher;

    final changed = forceRebuild ||
        !_cacheValid ||
        _cachedLocale != locale ||
        _cachedComparator != nextComparator ||
        _cachedFilterMatcher != nextFilterMatcher ||
        !alpha2ListsEqual(_cachedSelectable, nextSelectable) ||
        !alpha2ListsEqual(_cachedExcluded, nextExcluded) ||
        !alpha2ListsEqual(_cachedFavorites, nextFavorites);

    if (!changed) return false;

    final list = resolveCountryList(
      selectableCountries: widget.selectableCountries,
      excludedCountries: widget.excludedCountries,
      favoriteCountries: widget.favoriteCountries,
      sortByName: widget.sortByName,
      comparator: widget.comparator,
      locale: locale,
      countryTheme: countryTheme,
    );

    final availableAlpha2 = {for (final country in list) country.alpha2};
    _selectedAlpha2.retainWhere(availableAlpha2.contains);
    if (widget.maxSelections != null &&
        _selectedAlpha2.length > widget.maxSelections!) {
      final kept = <String>{};
      for (final country in list) {
        if (_selectedAlpha2.contains(country.alpha2)) {
          kept.add(country.alpha2);
          if (kept.length == widget.maxSelections!) break;
        }
      }
      _selectedAlpha2
        ..clear()
        ..addAll(kept);
    }

    final labels = <String, String>{
      for (final country in list)
        country.alpha2: country.isoLocalizedShortNameOrDefault(locale),
    };

    _allCountries = list;
    _labelCache = labels;
    _cachedLocale = locale;
    _cachedSelectable = nextSelectable;
    _cachedExcluded = nextExcluded;
    _cachedFavorites = nextFavorites;
    _cachedComparator = nextComparator;
    _cachedFilterMatcher = nextFilterMatcher;
    _cacheValid = true;
    _recomputeVisibleCountries();
    _recomputeSelectedList();
    return true;
  }

  void _recomputeVisibleCountries() {
    final locale = _cachedLocale ?? context.currentLocale;
    final matcher = _cachedFilterMatcher;
    if (_query.trim().isEmpty) {
      _visibleCountries = _allCountries;
    } else if (matcher != null) {
      _visibleCountries = _allCountries
          .where((c) => matcher(c, _query, locale))
          .toList(growable: false);
    } else {
      _visibleCountries = _allCountries.search(_query, locale: locale);
    }
  }

  void _recomputeSelectedList() {
    if (_selectedAlpha2.isEmpty) {
      _selectedList = const [];
      return;
    }
    _selectedList = List<Country>.unmodifiable([
      for (final country in _allCountries)
        if (_selectedAlpha2.contains(country.alpha2)) country,
    ]);
  }

  void _updateQuery(String value) {
    if (_query != value) {
      setState(() {
        _query = value;
        _recomputeVisibleCountries();
      });
    }
    widget.onSearchChanged?.call(value);
  }

  void _clearQuery() {
    final hadQuery = _query.isNotEmpty || _effectiveSearchController.text.isNotEmpty;
    _effectiveSearchController.clear();
    if (hadQuery) {
      _updateQuery('');
    }
  }

  void _toggle(Country country) {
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
      _recomputeSelectedList();
    });
    widget.onSelectionChanged?.call(_selectedList);
  }

  Widget _buildRow(
    BuildContext context,
    Country country,
    bool limitReached,
    CountryWidgetTheme? countryTheme,
  ) {
    final isSelected = _selectedAlpha2.contains(country.alpha2);
    final isDisabled = !isSelected && limitReached;
    final onToggle = isDisabled ? null : () => _toggle(country);

    if (widget.itemBuilder != null) {
      return widget.itemBuilder!(
        context,
        country,
        isSelected,
        isDisabled,
        onToggle,
      );
    }

    final subtitleParts = <String>[
      if (widget.showAlpha2) country.alpha2,
      if (widget.showCallingCode) country.dialCode,
      if (widget.showCurrencyCode) country.currencyCode,
    ];

    return CheckboxListTile(
      key: ValueKey<String>(country.alpha2),
      value: isSelected,
      enabled: !isDisabled,
      activeColor: widget.activeColor,
      checkColor: widget.checkColor,
      checkboxShape: widget.checkboxShape,
      controlAffinity: widget.controlAffinity,
      contentPadding:
          widget.itemContentPadding ?? countryTheme?.itemContentPadding,
      secondary: widget.showFlag
          ? CountryFlag(
              country: country,
              size: widget.flagSize,
              shape: widget.flagShape,
              displayMode: widget.flagDisplayMode,
              includeSemantics: false,
              builder: widget.flagBuilder,
            )
          : null,
      title: widget.titleBuilder != null
          ? widget.titleBuilder!(context, country)
          : Text(
              _labelCache[country.alpha2] ?? country.isoShortName,
              style: widget.itemTitleStyle ?? countryTheme?.itemTitleStyle,
            ),
      subtitle: widget.subtitleBuilder != null
          ? DefaultTextStyle.merge(
              style:
                  widget.itemSubtitleStyle ?? countryTheme?.itemSubtitleStyle,
              child: widget.subtitleBuilder!(context, country),
            )
          : subtitleParts.isEmpty
              ? null
              : Text(
                  subtitleParts.join(' · '),
                  style: widget.itemSubtitleStyle ??
                      countryTheme?.itemSubtitleStyle,
                ),
      onChanged: onToggle == null ? null : (_) => onToggle(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final countryTheme = CountryWidgetTheme.maybeOf(context);
    final locale = _cachedLocale ?? widget.locale ?? context.currentLocale;
    final theme = Theme.of(context);
    final visibleCountries = _visibleCountries;
    final selectedList = _selectedList;
    final limitReached = widget.maxSelections != null &&
        selectedList.length >= widget.maxSelections!;
    final allVisibleSelected = visibleCountries.isNotEmpty &&
        visibleCountries.every((c) => _selectedAlpha2.contains(c.alpha2));
    final textScale = MediaQuery.textScalerOf(context).scale(14.0) / 14.0;
    final effectiveChipsHeight = textScale > 1.0
        ? widget.selectedChipsHeight * textScale
        : widget.selectedChipsHeight;

    final effectiveSearchBuilder =
        widget.searchFieldBuilder ?? countryTheme?.searchFieldBuilder;
    final effectiveSearchPadding = widget.searchPadding ??
        countryTheme?.searchPadding ??
        const EdgeInsets.fromLTRB(16, 8, 16, 4);
    final effectiveSearchHint = widget.searchHintText ??
        countryTheme?.searchHintText ??
        'Search country, code, or dial code';
    final effectiveEmptyBuilder =
        widget.emptyBuilder ?? countryTheme?.emptyBuilder;
    final effectiveEmptyText = widget.emptyText ??
        countryTheme?.emptyResultsText ??
        'No countries found';
    final effectiveConfirmText =
        widget.confirmButtonText ?? countryTheme?.confirmButtonText ?? 'Done';
    final effectiveConfirmStyle =
        widget.confirmButtonStyle ?? countryTheme?.confirmButtonStyle;
    final effectiveSelectAllText =
        widget.selectAllText ?? countryTheme?.selectAllText ?? 'Select all';
    final effectiveClearAllText =
        widget.clearAllText ?? countryTheme?.clearAllText ?? 'Clear';

    final Widget listContent = visibleCountries.isEmpty
        ? buildCountryPickerEmptyState(
            context: context,
            emptyText: effectiveEmptyText,
            emptyBuilder: effectiveEmptyBuilder,
            scrollController: widget.scrollController,
            shrinkWrap: widget.shrinkWrap,
          )
        : RepaintBoundary(
            child: widget.separatorBuilder != null
                ? ListView.separated(
                    controller: widget.scrollController,
                    padding: widget.listPadding,
                    physics: widget.physics,
                    shrinkWrap: widget.shrinkWrap,
                    itemCount: visibleCountries.length,
                    separatorBuilder: widget.separatorBuilder!,
                    itemBuilder: (context, index) => _buildRow(
                      context,
                      visibleCountries[index],
                      limitReached,
                      countryTheme,
                    ),
                  )
                : ListView.builder(
                    controller: widget.scrollController,
                    padding: widget.listPadding,
                    physics: widget.physics,
                    shrinkWrap: widget.shrinkWrap,
                    itemCount: visibleCountries.length,
                    itemBuilder: (context, index) => _buildRow(
                      context,
                      visibleCountries[index],
                      limitReached,
                      countryTheme,
                    ),
                  ),
          );

    return Column(
      mainAxisSize: widget.shrinkWrap ? MainAxisSize.min : MainAxisSize.max,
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
                    decoration: buildCountrySearchDecoration(
                      widgetDecoration: widget.searchDecoration,
                      themeDecoration: countryTheme?.searchDecoration,
                      widgetHintText: widget.searchHintText,
                      fallbackHintText: effectiveSearchHint,
                      query: _query,
                      clearTooltip: widget.clearSearchTooltip,
                      onClear: _clearQuery,
                    ),
                    onChanged: _updateQuery,
                  ),
                ),
        if (widget.showSelectAllActions)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                widget.selectionSummaryBuilder != null
                    ? widget.selectionSummaryBuilder!(
                        context,
                        selectedList,
                        widget.maxSelections,
                      )
                    : Text(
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
                    onPressed: visibleCountries.isEmpty || allVisibleSelected
                        ? null
                        : () {
                            setState(() {
                              for (final country in visibleCountries) {
                                _selectedAlpha2.add(country.alpha2);
                              }
                              _recomputeSelectedList();
                            });
                            widget.onSelectionChanged?.call(_selectedList);
                          },
                    child: Text(effectiveSelectAllText),
                  ),
                TextButton(
                  onPressed: selectedList.isEmpty
                      ? null
                      : () {
                          setState(() {
                            _selectedAlpha2.clear();
                            _selectedList = const [];
                          });
                          widget.onSelectionChanged?.call(const []);
                        },
                  child: Text(effectiveClearAllText),
                ),
              ],
            ),
          ),
        if (widget.showSelectedChips && selectedList.isNotEmpty)
          RepaintBoundary(
            child: SizedBox(
              height: effectiveChipsHeight,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: selectedList.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final country = selectedList[index];
                  if (widget.chipBuilder != null) {
                    return KeyedSubtree(
                      key: ValueKey<String>(country.alpha2),
                      child: widget.chipBuilder!(
                        context,
                        country,
                        () => _toggle(country),
                      ),
                    );
                  }
                  return CountryChip(
                    key: ValueKey<String>(country.alpha2),
                    country: country,
                    precomputedLabel: _labelCache[country.alpha2],
                    showFlag: widget.showFlag,
                    flagShape: widget.flagShape,
                    flagDisplayMode: widget.flagDisplayMode,
                    flagBuilder: widget.flagBuilder,
                    locale: locale,
                    onDeleted: () => _toggle(country),
                  );
                },
              ),
            ),
          ),
        if (widget.shrinkWrap) listContent else Expanded(child: listContent),
        if (widget.footer != null) widget.footer!,
        if (widget.onConfirm != null)
          SafeArea(
            top: false,
            child: widget.confirmButtonBuilder != null
                ? widget.confirmButtonBuilder!(
                    context,
                    selectedList,
                    () => widget.onConfirm!(selectedList),
                  )
                : Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: effectiveConfirmStyle,
                        onPressed: () => widget.onConfirm!(selectedList),
                        child: Text(effectiveConfirmText),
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
  Iterable<Country>? favoriteCountries,
  Iterable<Country>? excludedCountries,
  Iterable<Country> initialSelectedCountries = const [],
  String? title,
  Widget? titleWidget,
  TextStyle? titleStyle,
  EdgeInsetsGeometry titlePadding = const EdgeInsets.fromLTRB(16, 0, 16, 8),
  int? maxSelections,
  bool sortByName = true,
  Comparator<Country>? comparator,
  CountryFilterMatcher? filterMatcher,
  bool showSearch = true,
  bool autofocusSearch = false,
  String? searchHintText,
  InputDecoration? searchDecoration,
  CountrySearchFieldBuilder? searchFieldBuilder,
  Widget? header,
  Widget? footer,
  bool showSelectedChips = true,
  CountryMultiPickerChipBuilder? chipBuilder,
  bool showSelectAllActions = true,
  CountryMultiPickerSummaryBuilder? selectionSummaryBuilder,
  bool showFlag = true,
  double? flagSize,
  CountryFlagShape? flagShape,
  CountryFlagDisplayMode? flagDisplayMode,
  CountryFlagBuilder? flagBuilder,
  bool showCallingCode = false,
  bool showCurrencyCode = false,
  bool showAlpha2 = false,
  CountryMultiPickerItemBuilder? itemBuilder,
  CountryWidgetBuilder? titleBuilder,
  CountryWidgetBuilder? subtitleBuilder,
  IndexedWidgetBuilder? separatorBuilder,
  String? emptyText,
  WidgetBuilder? emptyBuilder,
  String? confirmButtonText,
  ButtonStyle? confirmButtonStyle,
  CountryMultiPickerConfirmBuilder? confirmButtonBuilder,
  String? clearAllText,
  String? selectAllText,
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
  double initialChildSize = 0.8,
  double minChildSize = 0.45,
  double maxChildSize = 0.95,
}) {
  final countryTheme = CountryWidgetTheme.maybeOf(context);
  return showModalBottomSheet<List<Country>>(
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
      final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      final effectiveInitialSize = bottomInset > 0
          ? math.min(maxChildSize, math.max(initialChildSize, 0.9))
          : initialChildSize;
      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: effectiveInitialSize,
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
                  child: CountryMultiPicker(
                    selectableCountries: selectableCountries,
                    favoriteCountries: favoriteCountries,
                    excludedCountries: excludedCountries,
                    initialSelectedCountries: initialSelectedCountries,
                    maxSelections: maxSelections,
                    sortByName: sortByName,
                    comparator: comparator,
                    filterMatcher: filterMatcher,
                    showSearch: showSearch,
                    autofocusSearch: autofocusSearch,
                    searchHintText: searchHintText,
                    searchDecoration: searchDecoration,
                    searchFieldBuilder: searchFieldBuilder,
                    header: header,
                    footer: footer,
                    showSelectedChips: showSelectedChips,
                    chipBuilder: chipBuilder,
                    showSelectAllActions: showSelectAllActions,
                    selectionSummaryBuilder: selectionSummaryBuilder,
                    showFlag: showFlag,
                    flagSize: flagSize,
                    flagShape: flagShape,
                    flagDisplayMode: flagDisplayMode,
                    flagBuilder: flagBuilder,
                    showCallingCode: showCallingCode,
                    showCurrencyCode: showCurrencyCode,
                    showAlpha2: showAlpha2,
                    itemBuilder: itemBuilder,
                    titleBuilder: titleBuilder,
                    subtitleBuilder: subtitleBuilder,
                    separatorBuilder: separatorBuilder,
                    emptyText: emptyText,
                    emptyBuilder: emptyBuilder,
                    confirmButtonText: confirmButtonText,
                    confirmButtonStyle: confirmButtonStyle,
                    confirmButtonBuilder: confirmButtonBuilder,
                    clearAllText: clearAllText,
                    selectAllText: selectAllText,
                    scrollController: scrollController,
                    locale: locale,
                    onConfirm: (selected) =>
                        Navigator.of(sheetContext).pop(selected),
                  ),
                ),
              ],
            );
          },
        ),
      );
    },
  );
}

/// Presents a [CountryMultiPicker] inside a responsive [Dialog] and returns the
/// confirmed list of selected countries, or `null` if dismissed.
Future<List<Country>?> showCountryMultiPickerDialog({
  required BuildContext context,
  Iterable<Country> selectableCountries = Countries.values,
  Iterable<Country>? favoriteCountries,
  Iterable<Country>? excludedCountries,
  Iterable<Country> initialSelectedCountries = const [],
  String? title = 'Select countries',
  Widget? titleWidget,
  TextStyle? titleStyle,
  bool showCloseButton = true,
  Widget? closeIcon,
  int? maxSelections,
  bool sortByName = true,
  Comparator<Country>? comparator,
  CountryFilterMatcher? filterMatcher,
  bool showSearch = true,
  bool autofocusSearch = false,
  String? searchHintText,
  InputDecoration? searchDecoration,
  CountrySearchFieldBuilder? searchFieldBuilder,
  Widget? header,
  Widget? footer,
  bool showSelectedChips = true,
  CountryMultiPickerChipBuilder? chipBuilder,
  bool showSelectAllActions = true,
  CountryMultiPickerSummaryBuilder? selectionSummaryBuilder,
  bool showFlag = true,
  double? flagSize,
  CountryFlagShape? flagShape,
  CountryFlagDisplayMode? flagDisplayMode,
  CountryFlagBuilder? flagBuilder,
  bool showCallingCode = false,
  bool showCurrencyCode = false,
  bool showAlpha2 = false,
  CountryMultiPickerItemBuilder? itemBuilder,
  CountryWidgetBuilder? titleBuilder,
  CountryWidgetBuilder? subtitleBuilder,
  IndexedWidgetBuilder? separatorBuilder,
  String? emptyText,
  WidgetBuilder? emptyBuilder,
  String? confirmButtonText,
  ButtonStyle? confirmButtonStyle,
  CountryMultiPickerConfirmBuilder? confirmButtonBuilder,
  String? clearAllText,
  String? selectAllText,
  Locale? locale,
  Color? backgroundColor,
  Color? barrierColor,
  bool barrierDismissible = true,
  double? elevation,
  ShapeBorder? shape,
  EdgeInsets? insetPadding,
  bool useRootNavigator = true,
  double maxWidth = 480,
  double maxHeight = 620,
}) {
  final countryTheme = CountryWidgetTheme.maybeOf(context);
  return showDialog<List<Country>>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor,
    useRootNavigator: useRootNavigator,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor:
            backgroundColor ?? countryTheme?.pickerBackgroundColor,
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
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 4),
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
                child: CountryMultiPicker(
                  selectableCountries: selectableCountries,
                  favoriteCountries: favoriteCountries,
                  excludedCountries: excludedCountries,
                  initialSelectedCountries: initialSelectedCountries,
                  maxSelections: maxSelections,
                  sortByName: sortByName,
                  comparator: comparator,
                  filterMatcher: filterMatcher,
                  showSearch: showSearch,
                  autofocusSearch: autofocusSearch,
                  searchHintText: searchHintText,
                  searchDecoration: searchDecoration,
                  searchFieldBuilder: searchFieldBuilder,
                  header: header,
                  footer: footer,
                  showSelectedChips: showSelectedChips,
                  chipBuilder: chipBuilder,
                  showSelectAllActions: showSelectAllActions,
                  selectionSummaryBuilder: selectionSummaryBuilder,
                  showFlag: showFlag,
                  flagSize: flagSize,
                  flagShape: flagShape,
                  flagDisplayMode: flagDisplayMode,
                  flagBuilder: flagBuilder,
                  showCallingCode: showCallingCode,
                  showCurrencyCode: showCurrencyCode,
                  showAlpha2: showAlpha2,
                  itemBuilder: itemBuilder,
                  titleBuilder: titleBuilder,
                  subtitleBuilder: subtitleBuilder,
                  separatorBuilder: separatorBuilder,
                  emptyText: emptyText,
                  emptyBuilder: emptyBuilder,
                  confirmButtonText: confirmButtonText,
                  confirmButtonStyle: confirmButtonStyle,
                  confirmButtonBuilder: confirmButtonBuilder,
                  clearAllText: clearAllText,
                  selectAllText: selectAllText,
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
