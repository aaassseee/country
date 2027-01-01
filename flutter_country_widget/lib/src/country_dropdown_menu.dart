import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_flag.dart';
import 'country_resolution_utils.dart';
import 'country_widget_theme.dart';
import 'widget.dart';

/// Builder for creating a custom [DropdownMenuEntry] for a [Country].
typedef CountryDropdownMenuEntryBuilder = DropdownMenuEntry<Country> Function(
  BuildContext context,
  Country country,
);

/// A high-performance Material 3 country dropdown menu backed by a virtualized
/// [ListView.builder] overlay so opening and filtering across all 249 countries
/// stays smooth at 60/120fps.
///
/// Unlike Flutter's stock [DropdownMenu] (which eagerly lays out and measures
/// every menu entry synchronously on open), [CountryDropdownMenu] caches the
/// sorted country list and builds only the visible rows inside an
/// [OverlayPortal].
class CountryDropdownMenu extends StatefulWidget {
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
    this.flagSize,
    this.flagShape,
    this.flagDisplayMode,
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
    this.itemExtent = kMinInteractiveDimension,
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
    this.emptyText,
    this.emptyBuilder,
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

  /// Size of the embedded [CountryFlag]. Falls back to
  /// [CountryWidgetTheme.flagSize] or `20`.
  final double? flagSize;

  /// Shape override for the embedded [CountryFlag].
  final CountryFlagShape? flagShape;

  /// Display mode override for the embedded [CountryFlag].
  final CountryFlagDisplayMode? flagDisplayMode;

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

  /// Whether typing highlights matching entries when [enableFilter] is `false`.
  final bool enableSearch;

  /// Whether tapping the field focuses the text input for typing/filtering.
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

  /// Optional fixed width of the menu trigger and overlay.
  final double? width;

  /// Maximum height of the dropdown overlay menu.
  final double? menuHeight;

  /// Fixed height of each row in the virtualized dropdown menu list.
  ///
  /// Defaults to [kMinInteractiveDimension] (`48.0`) for O(1) layout.
  final double itemExtent;

  /// Optional [TextEditingController] for the input field.
  final TextEditingController? controller;

  /// Optional [FocusNode] for the input field.
  final FocusNode? focusNode;

  /// Optional leading icon inside the text field.
  final Widget? leadingIcon;

  /// Optional trailing icon inside the text field when closed.
  final Widget? trailingIcon;

  /// Optional trailing icon shown while the menu is open.
  final Widget? selectedTrailingIcon;

  /// Text style for the text input field.
  final TextStyle? textStyle;

  /// Horizontal text alignment inside the input field.
  final TextAlign textAlign;

  /// Custom [InputDecorationTheme] for the text field.
  final InputDecorationTheme? inputDecorationTheme;

  /// Custom [MenuStyle] for the dropdown overlay surface.
  final MenuStyle? menuStyle;

  /// Optional expanded insets for filling available width.
  final EdgeInsetsGeometry? expandedInsets;

  /// Optional alignment offset for the overlay menu.
  final Offset? alignmentOffset;

  /// Controls how menus close when an entry is selected.
  final DropdownMenuCloseBehavior closeBehavior;

  /// Optional custom search callback.
  final SearchCallback<Country>? searchCallback;

  /// Custom text label generator for each [Country] entry.
  final CountryLabelBuilder? labelBuilder;

  /// Full entry builder overriding the default [DropdownMenuEntry] creation.
  final CountryDropdownMenuEntryBuilder? entryBuilder;

  /// Simple text override shown when filtering yields no matching countries.
  final String? emptyText;

  /// Custom widget builder shown when filtering yields no matching countries.
  final WidgetBuilder? emptyBuilder;

  /// Optional [Locale] override.
  final Locale? locale;

  @override
  State<CountryDropdownMenu> createState() => _CountryDropdownMenuState();
}

class _CountryDropdownMenuState extends State<CountryDropdownMenu> {
  final LayerLink _layerLink = LayerLink();
  final OverlayPortalController _overlayController = OverlayPortalController();
  final GlobalKey _triggerKey = GlobalKey();
  final Object _tapRegionGroupId = Object();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _trailingIconFocusNode = FocusNode(
    canRequestFocus: false,
    skipTraversal: true,
  );

  TextEditingController? _internalController;
  FocusNode? _internalFocusNode;

  Country? _selectedCountry;
  List<Country> _sortedCountries = const [];
  Map<String, String> _labelCache = const {};
  List<Country> _visibleCountries = const [];

  Locale? _cachedLocale;
  List<String> _cachedSelectable = const [];
  List<String> _cachedExcluded = const [];
  List<String> _cachedFavorites = const [];
  Comparator<Country>? _cachedComparator;
  CountryFilterMatcher? _cachedFilterMatcher;
  bool _cacheValid = false;

  bool _isOpen = false;
  bool _isFiltering = false;
  String _query = '';
  int _highlightedIndex = -1;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  void initState() {
    super.initState();
    _selectedCountry = widget.initialSelection;
    if (widget.controller == null) {
      _internalController = TextEditingController();
    }
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
    _effectiveFocusNode.addListener(_handleFocusChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final rebuilt = _syncCountryCacheIfNeeded();
    if (rebuilt && !_isOpen) {
      _syncControllerTextForSelection(deferIfExternal: true);
    }
  }

  @override
  void didUpdateWidget(covariant CountryDropdownMenu oldWidget) {
    super.didUpdateWidget(oldWidget);

    var controllerChanged = false;
    if (widget.controller != oldWidget.controller) {
      controllerChanged = true;
      if (oldWidget.controller == null) {
        _internalController?.dispose();
        _internalController = null;
      }
      if (widget.controller == null) {
        _internalController = TextEditingController();
      }
    }

    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _internalFocusNode)
          ?.removeListener(_handleFocusChanged);
      if (oldWidget.focusNode == null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      }
      if (widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
      _effectiveFocusNode.addListener(_handleFocusChanged);
    }

    final forceCacheRebuild = widget.sortByName != oldWidget.sortByName ||
        widget.type != oldWidget.type ||
        widget.labelBuilder != oldWidget.labelBuilder ||
        widget.entryBuilder != oldWidget.entryBuilder;

    final rebuilt = _syncCountryCacheIfNeeded(forceRebuild: forceCacheRebuild);
    if (!rebuilt && widget.enableFilter != oldWidget.enableFilter) {
      _recomputeVisibleCountries();
    }

    final selectionChanged =
        widget.initialSelection?.alpha2 != oldWidget.initialSelection?.alpha2;
    if (selectionChanged) {
      _selectedCountry = widget.initialSelection;
    }
    if (selectionChanged || controllerChanged || (rebuilt && !_isOpen)) {
      _syncControllerTextForSelection(deferIfExternal: true);
    }

    if (!widget.enabled && _isOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _isOpen && !widget.enabled) {
          _closeMenu();
        }
      });
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_handleFocusChanged);
    _trailingIconFocusNode.dispose();
    _scrollController.dispose();
    _internalController?.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _handleFocusChanged() {
    if (!_effectiveFocusNode.hasFocus && _isOpen) {
      _closeMenu();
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

    final countries = resolveCountryList(
      selectableCountries: widget.selectableCountries,
      excludedCountries: widget.excludedCountries,
      favoriteCountries: widget.favoriteCountries,
      sortByName: widget.sortByName,
      comparator: widget.comparator,
      locale: locale,
      countryTheme: countryTheme,
    );

    final labels = <String, String>{};
    if (widget.entryBuilder == null) {
      for (final country in countries) {
        labels[country.alpha2] = _computeLabel(country, locale);
      }
    }

    _sortedCountries = countries;
    _labelCache = labels;
    _cachedLocale = locale;
    _cachedSelectable = nextSelectable;
    _cachedExcluded = nextExcluded;
    _cachedFavorites = nextFavorites;
    _cachedComparator = nextComparator;
    _cachedFilterMatcher = nextFilterMatcher;
    _cacheValid = true;
    _recomputeVisibleCountries();
    return true;
  }

  String _computeLabel(Country country, Locale locale) {
    if (widget.entryBuilder != null) {
      return widget.entryBuilder!(context, country).label;
    }
    if (widget.labelBuilder != null) {
      return widget.labelBuilder!(context, country);
    }
    return switch (widget.type) {
      CountryDropDownButtonType.name =>
        country.isoLocalizedShortNameOrDefault(locale),
      CountryDropDownButtonType.callingCode =>
        '${country.dialCode} ${country.isoLocalizedShortNameOrDefault(locale)}',
      CountryDropDownButtonType.currency =>
        '${country.currencyCode} · ${country.isoLocalizedShortNameOrDefault(locale)}',
    };
  }

  void _syncControllerTextForSelection({bool deferIfExternal = false}) {
    if (deferIfExternal && widget.controller != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _isOpen) return;
        _syncControllerTextForSelection();
      });
      return;
    }

    final selected = _selectedCountry;
    final TextEditingValue targetValue;
    if (selected == null) {
      targetValue = TextEditingValue.empty;
    } else {
      final label = _labelCache[selected.alpha2] ??
          _computeLabel(selected, _cachedLocale ?? context.currentLocale);
      targetValue = TextEditingValue(
        text: label,
        selection: TextSelection.collapsed(offset: label.length),
      );
    }

    if (_effectiveController.text != targetValue.text) {
      _effectiveController.value = targetValue;
    }
  }

  void _recomputeVisibleCountries() {
    if (!_isFiltering || !widget.enableFilter || _query.trim().isEmpty) {
      _visibleCountries = _sortedCountries;
    } else {
      final locale = _cachedLocale ?? context.currentLocale;
      final matcher = _cachedFilterMatcher;
      if (matcher != null) {
        _visibleCountries = _sortedCountries
            .where((c) => matcher(c, _query, locale))
            .toList();
      } else {
        _visibleCountries = _sortedCountries.search(_query, locale: locale);
      }
    }

    if (_visibleCountries.isEmpty) {
      _highlightedIndex = -1;
    } else if (_selectedCountry != null) {
      _highlightedIndex = _visibleCountries
          .indexWhere((c) => c.alpha2 == _selectedCountry!.alpha2);
    } else {
      _highlightedIndex = -1;
    }
  }

  bool _isEntryEnabled(BuildContext context, Country country) {
    if (widget.entryBuilder == null) return true;
    return widget.entryBuilder!(context, country).enabled;
  }

  int _findNextEnabledIndex(int start, int step) {
    final len = _visibleCountries.length;
    if (len == 0) return -1;
    var index = start;
    for (var i = 0; i < len; i++) {
      index = (index + step + len) % len;
      if (_isEntryEnabled(context, _visibleCountries[index])) {
        return index;
      }
    }
    return -1;
  }

  void _openMenu({bool resetFilter = true}) {
    if (!widget.enabled) return;

    if (resetFilter) {
      _isFiltering = false;
      _query = '';
      _recomputeVisibleCountries();
    }

    setState(() => _isOpen = true);
    _overlayController.show();

    if (_highlightedIndex > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scrollController.hasClients) return;
        final targetOffset = (_highlightedIndex * widget.itemExtent)
            .clamp(0.0, _scrollController.position.maxScrollExtent);
        _scrollController.jumpTo(targetOffset);
      });
    }
  }

  void _closeMenu({bool restoreSelectionText = true}) {
    if (!_isOpen) return;
    _overlayController.hide();
    setState(() {
      _isOpen = false;
      _isFiltering = false;
      _query = '';
    });
    if (restoreSelectionText) {
      _syncControllerTextForSelection();
    }
  }

  void _toggleMenu() {
    if (_isOpen) {
      _closeMenu();
    } else {
      if (widget.requestFocusOnTap) {
        _effectiveFocusNode.requestFocus();
      }
      _openMenu();
    }
  }

  void _selectCountry(Country country) {
    _selectedCountry = country;
    _syncControllerTextForSelection();
    if (widget.closeBehavior != DropdownMenuCloseBehavior.none) {
      _closeMenu(restoreSelectionText: false);
      _effectiveFocusNode.unfocus();
    } else {
      setState(() {});
    }
    widget.onSelected?.call(country);
  }

  int? _findSearchHighlightIndex(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _visibleCountries.isEmpty) return null;

    if (widget.searchCallback != null) {
      final locale = _cachedLocale ?? context.currentLocale;
      final entries = <DropdownMenuEntry<Country>>[
        for (final country in _visibleCountries)
          widget.entryBuilder != null
              ? widget.entryBuilder!(context, country)
              : DropdownMenuEntry<Country>(
                  value: country,
                  label: _labelCache[country.alpha2] ??
                      _computeLabel(country, locale),
                ),
      ];
      final idx = widget.searchCallback!(entries, text);
      if (idx != null && idx >= 0 && idx < _visibleCountries.length) {
        return idx;
      }
      return null;
    }

    final locale = _cachedLocale ?? context.currentLocale;
    final matcher = _cachedFilterMatcher;
    final idx = _visibleCountries.indexWhere((c) {
      if (!_isEntryEnabled(context, c)) return false;
      return matcher != null
          ? matcher(c, text, locale)
          : c.matchesQuery(text, locale: locale);
    });
    return idx >= 0 ? idx : null;
  }

  void _handleTextChanged(String text) {
    if (!widget.enabled) return;

    final wasClosed = !_isOpen;
    int? scrollTarget;

    setState(() {
      _query = text;
      _isFiltering = true;
      _recomputeVisibleCountries();
      if (widget.enableSearch && text.trim().isNotEmpty) {
        final idx = _findSearchHighlightIndex(text) ??
            _findNextEnabledIndex(-1, 1);
        if (idx >= 0) {
          _highlightedIndex = idx;
          scrollTarget = idx;
        }
      }
      if (wasClosed) {
        _isOpen = true;
      }
    });

    if (wasClosed) {
      _overlayController.show();
    }

    if (scrollTarget != null) {
      final target = scrollTarget!;
      if (_scrollController.hasClients) {
        _scrollToIndex(target);
      } else {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _scrollToIndex(target);
        });
      }
    }
  }

  void _scrollToIndex(int index) {
    if (!_scrollController.hasClients || index < 0) return;
    final itemTop = index * widget.itemExtent;
    final itemBottom = itemTop + widget.itemExtent;
    final current = _scrollController.offset;
    final viewport = _scrollController.position.viewportDimension;
    if (itemTop < current) {
      _scrollController.jumpTo(itemTop);
    } else if (itemBottom > current + viewport) {
      _scrollController.jumpTo(itemBottom - viewport);
    }
  }

  void _selectHighlightedIfEnabled() {
    if (!_isOpen ||
        _highlightedIndex < 0 ||
        _highlightedIndex >= _visibleCountries.length) {
      return;
    }
    final country = _visibleCountries[_highlightedIndex];
    if (_isEntryEnabled(context, country)) {
      _selectCountry(country);
    }
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape &&
        _isOpen) {
      _closeMenu();
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      if (!_isOpen) {
        _openMenu();
        return KeyEventResult.handled;
      }
      final next = _findNextEnabledIndex(_highlightedIndex, 1);
      if (next >= 0) {
        setState(() => _highlightedIndex = next);
        _scrollToIndex(next);
      }
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowUp && _isOpen) {
      final start =
          _highlightedIndex < 0 ? _visibleCountries.length : _highlightedIndex;
      final prev = _findNextEnabledIndex(start, -1);
      if (prev >= 0) {
        setState(() => _highlightedIndex = prev);
        _scrollToIndex(prev);
      }
      return KeyEventResult.handled;
    }

    if (event is KeyDownEvent &&
        (event.logicalKey == LogicalKeyboardKey.enter ||
            event.logicalKey == LogicalKeyboardKey.numpadEnter) &&
        _isOpen &&
        _highlightedIndex >= 0 &&
        _highlightedIndex < _visibleCountries.length) {
      _selectHighlightedIfEnabled();
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  Widget _buildOverlay(BuildContext context) {
    final theme = Theme.of(context);
    final countryTheme = CountryWidgetTheme.maybeOf(context);
    final menuStyle = widget.menuStyle ?? theme.dropdownMenuTheme.menuStyle;
    final backgroundColor = menuStyle?.backgroundColor?.resolve(const {}) ??
        countryTheme?.pickerBackgroundColor ??
        theme.colorScheme.surfaceContainer;
    final elevation = menuStyle?.elevation?.resolve(const {}) ?? 3.0;
    final shape = menuStyle?.shape?.resolve(const {}) ??
        countryTheme?.pickerShape ??
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(4));
    final shadowColor = menuStyle?.shadowColor?.resolve(const {});
    final surfaceTintColor = menuStyle?.surfaceTintColor?.resolve(const {});
    final emptyText = widget.emptyText ??
        countryTheme?.emptyResultsText ??
        'No countries found';
    final emptyBuilder = widget.emptyBuilder ?? countryTheme?.emptyBuilder;

    final screenSize = MediaQuery.sizeOf(context);
    final viewInsets = MediaQuery.viewInsetsOf(context);
    final padding = MediaQuery.paddingOf(context);
    final desiredHeight = widget.menuHeight ?? 320.0;
    final renderBox =
        _triggerKey.currentContext?.findRenderObject() as RenderBox?;

    double triggerWidth;
    bool openAbove;
    double maxOverlayHeight;
    if (renderBox != null && renderBox.hasSize) {
      final topLeft = renderBox.localToGlobal(Offset.zero);
      final size = renderBox.size;
      triggerWidth = widget.width ?? size.width;

      final spaceBelow = math.max(
        0.0,
        screenSize.height -
            viewInsets.bottom -
            padding.bottom -
            (topLeft.dy + size.height) -
            8,
      );
      final spaceAbove = math.max(0.0, topLeft.dy - padding.top - 8);

      if (spaceBelow >= desiredHeight || spaceBelow >= spaceAbove) {
        openAbove = false;
        maxOverlayHeight = math.min(desiredHeight, spaceBelow);
      } else {
        openAbove = true;
        maxOverlayHeight = math.min(desiredHeight, spaceAbove);
      }
    } else {
      triggerWidth = widget.width ?? 240;
      openAbove = false;
      maxOverlayHeight = desiredHeight;
    }

    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final offset = widget.alignmentOffset ?? Offset.zero;
    final followerOffset = openAbove
        ? Offset(offset.dx, -4 + offset.dy)
        : Offset(offset.dx, 4 + offset.dy);

    final count = _visibleCountries.length;
    const verticalPadding = 8.0;
    final listHeight = count == 0
        ? math.min(maxOverlayHeight, 72.0)
        : math.min(
            maxOverlayHeight,
            count * widget.itemExtent + verticalPadding,
          );

    final targetAnchor = openAbove
        ? (isRtl ? Alignment.topRight : Alignment.topLeft)
        : (isRtl ? Alignment.bottomRight : Alignment.bottomLeft);
    final followerAnchor = openAbove
        ? (isRtl ? Alignment.bottomRight : Alignment.bottomLeft)
        : (isRtl ? Alignment.topRight : Alignment.topLeft);

    return CompositedTransformFollower(
      link: _layerLink,
      showWhenUnlinked: false,
      targetAnchor: targetAnchor,
      followerAnchor: followerAnchor,
      offset: followerOffset,
      child: Align(
        alignment: followerAnchor,
        child: TapRegion(
          groupId: _tapRegionGroupId,
          onTapOutside: (_) {
            _closeMenu();
            _effectiveFocusNode.unfocus();
          },
          child: SizedBox(
            width: triggerWidth > 0 ? triggerWidth : null,
            child: Material(
              color: backgroundColor,
              elevation: elevation,
              shadowColor: shadowColor,
              surfaceTintColor: surfaceTintColor,
              shape: shape,
              clipBehavior: Clip.antiAlias,
              child: count == 0
                  ? SizedBox(
                      height: listHeight,
                      child: emptyBuilder?.call(context) ??
                          Center(
                            child: Text(
                              emptyText,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                    )
                  : SizedBox(
                      height: listHeight,
                      child: Scrollbar(
                        controller: _scrollController,
                        child: ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          itemExtent: widget.itemExtent,
                          itemCount: count,
                          itemBuilder: (context, index) => _buildMenuItem(
                            context,
                            _visibleCountries[index],
                            index,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, Country country, int index) {
    final theme = Theme.of(context);
    final countryTheme = CountryWidgetTheme.maybeOf(context);
    final isSelected = _selectedCountry?.alpha2 == country.alpha2;
    final isHighlighted = index == _highlightedIndex;

    if (widget.entryBuilder != null) {
      final entry = widget.entryBuilder!(context, country);
      return _MenuRow(
        enabled: entry.enabled,
        selected: isSelected,
        highlighted: isHighlighted,
        leading: entry.leadingIcon,
        trailing: entry.trailingIcon,
        title: entry.labelWidget ??
            Text(
              entry.label,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
        onTap: entry.enabled ? () => _selectCountry(country) : null,
      );
    }

    final locale = _cachedLocale ?? context.currentLocale;
    final label = _labelCache[country.alpha2] ?? _computeLabel(country, locale);

    return _MenuRow(
      enabled: true,
      selected: isSelected,
      highlighted: isHighlighted,
      leading: widget.showFlag
          ? CountryFlag(
              country: country,
              size: widget.flagSize ?? countryTheme?.flagSize ?? 20,
              shape: widget.flagShape,
              displayMode: widget.flagDisplayMode,
              includeSemantics: false,
              locale: locale,
              builder: widget.flagBuilder,
            )
          : null,
      trailing: isSelected
          ? Icon(Icons.check, size: 18, color: theme.colorScheme.primary)
          : null,
      title: Text(
        label,
        overflow: TextOverflow.ellipsis,
        maxLines: 1,
      ),
      onTap: () => _selectCountry(country),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isReadOnly =
        !widget.requestFocusOnTap || (!widget.enableFilter && !widget.enableSearch);
    final effectiveTrailing = IconButton(
      focusNode: _trailingIconFocusNode,
      tooltip: _isOpen ? 'Close menu' : 'Open menu',
      icon: _isOpen
          ? (widget.selectedTrailingIcon ?? const Icon(Icons.arrow_drop_up))
          : (widget.trailingIcon ?? const Icon(Icons.arrow_drop_down)),
      onPressed: widget.enabled ? _toggleMenu : null,
    );

    final effectiveBorder = widget.inputDecorationTheme?.border ??
        theme.dropdownMenuTheme.inputDecorationTheme?.border ??
        theme.inputDecorationTheme.border ??
        const OutlineInputBorder();

    final baseDecoration = InputDecoration(
      label: widget.label,
      hintText: widget.hintText,
      helperText: widget.helperText,
      errorText: widget.errorText,
      prefixIcon: widget.leadingIcon,
      suffixIcon: effectiveTrailing,
      border: effectiveBorder,
    );
    final decoration = widget.inputDecorationTheme != null
        ? baseDecoration.applyDefaults(widget.inputDecorationTheme!)
        : theme.dropdownMenuTheme.inputDecorationTheme != null
            ? baseDecoration
                .applyDefaults(theme.dropdownMenuTheme.inputDecorationTheme!)
            : baseDecoration.applyDefaults(theme.inputDecorationTheme);

    Widget field = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _handleKeyEvent,
      child: TapRegion(
        groupId: _tapRegionGroupId,
        child: CompositedTransformTarget(
          link: _layerLink,
          child: OverlayPortal(
            controller: _overlayController,
            overlayChildBuilder: _buildOverlay,
            child: TextField(
              key: _triggerKey,
              groupId: _tapRegionGroupId,
              controller: _effectiveController,
              focusNode: _effectiveFocusNode,
              enabled: widget.enabled,
              readOnly: isReadOnly,
              style: widget.textStyle,
              textAlign: widget.textAlign,
              decoration: decoration,
              onEditingComplete:
                  widget.closeBehavior == DropdownMenuCloseBehavior.none
                      ? () {}
                      : null,
              onTap: () {
                if (!_isOpen) {
                  _openMenu();
                } else if (isReadOnly) {
                  _closeMenu();
                }
              },
              onSubmitted: (_) => _selectHighlightedIfEnabled(),
              onChanged: widget.enableFilter || widget.enableSearch
                  ? _handleTextChanged
                  : null,
            ),
          ),
        ),
      ),
    );

    if (widget.width != null) {
      field = SizedBox(width: widget.width, child: field);
    } else if (widget.expandedInsets != null) {
      field = Padding(padding: widget.expandedInsets!, child: field);
    }

    return field;
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.enabled,
    required this.selected,
    required this.highlighted,
    required this.title,
    this.leading,
    this.trailing,
    this.onTap,
  });

  final bool enabled;
  final bool selected;
  final bool highlighted;
  final Widget title;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color? tileColor;
    if (selected) {
      tileColor = theme.colorScheme.secondaryContainer.withValues(alpha: 0.55);
    } else if (highlighted) {
      tileColor = theme.colorScheme.onSurface.withValues(alpha: 0.08);
    } else {
      tileColor = null;
    }

    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      child: InkWell(
        canRequestFocus: false,
        onTap: enabled ? onTap : null,
        child: ColoredBox(
          color: tileColor ?? Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: DefaultTextStyle(
                    style: (theme.textTheme.bodyLarge ?? const TextStyle())
                        .copyWith(
                      color: enabled
                          ? theme.colorScheme.onSurface
                          : theme.disabledColor,
                    ),
                    child: title,
                  ),
                ),
                if (trailing != null) ...[
                  const SizedBox(width: 8),
                  trailing!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
