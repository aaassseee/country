import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_flag.dart';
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

  TextEditingController? _internalController;
  FocusNode? _internalFocusNode;

  Country? _selectedCountry;
  List<Country> _sortedCountries = const [];
  Map<String, String> _labelCache = const {};
  List<Country> _visibleCountries = const [];

  Locale? _cachedLocale;
  CountryWidgetTheme? _cachedTheme;
  bool _cacheValid = false;

  bool _isOpen = false;
  bool _isFiltering = false;
  String _query = '';
  int _highlightedIndex = -1;

  // Measured geometry when the overlay opens.
  double _triggerWidth = 0;
  bool _openAbove = false;
  double _maxOverlayHeight = 320;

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
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = widget.locale ?? context.currentLocale;
    final countryTheme = CountryWidgetTheme.maybeOf(context);
    if (!_cacheValid ||
        _cachedLocale != locale ||
        _cachedTheme != countryTheme) {
      _rebuildCountryCache(locale, countryTheme);
      _syncControllerTextForSelection();
    }
  }

  @override
  void didUpdateWidget(covariant CountryDropdownMenu oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller != oldWidget.controller) {
      if (oldWidget.controller == null) {
        _internalController?.dispose();
        _internalController = null;
      }
      if (widget.controller == null) {
        _internalController = TextEditingController();
      }
    }

    if (widget.focusNode != oldWidget.focusNode) {
      if (oldWidget.focusNode == null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      }
      if (widget.focusNode == null) {
        _internalFocusNode = FocusNode();
      }
    }

    final needsCacheRebuild =
        widget.selectableCountries != oldWidget.selectableCountries ||
            widget.favoriteCountries != oldWidget.favoriteCountries ||
            widget.excludedCountries != oldWidget.excludedCountries ||
            widget.sortByName != oldWidget.sortByName ||
            widget.comparator != oldWidget.comparator ||
            widget.type != oldWidget.type ||
            widget.locale != oldWidget.locale ||
            widget.labelBuilder != oldWidget.labelBuilder ||
            widget.entryBuilder != oldWidget.entryBuilder;

    if (needsCacheRebuild) {
      _cacheValid = false;
      final locale = widget.locale ?? context.currentLocale;
      final countryTheme = CountryWidgetTheme.maybeOf(context);
      _rebuildCountryCache(locale, countryTheme);
    }

    if (widget.initialSelection?.alpha2 != oldWidget.initialSelection?.alpha2) {
      _selectedCountry = widget.initialSelection;
      _syncControllerTextForSelection();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _internalController?.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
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

  void _rebuildCountryCache(Locale locale, CountryWidgetTheme? countryTheme) {
    final excluded =
        widget.excludedCountries ?? countryTheme?.excludedCountries ?? const [];
    final favorites =
        widget.favoriteCountries ?? countryTheme?.favoriteCountries ?? const [];
    final comparator = widget.comparator ?? countryTheme?.comparator;

    var countries = widget.selectableCountries.exclude(excluded);
    if (comparator != null) {
      countries = List<Country>.of(countries)..sort(comparator);
    } else if (widget.sortByName) {
      countries = countries.sortedByName(locale);
    }
    if (favorites.isNotEmpty) {
      countries = countries.prioritize(favorites);
    }

    final labels = <String, String>{};
    if (widget.entryBuilder == null) {
      for (final country in countries) {
        labels[country.alpha2] = _computeLabel(country, locale);
      }
    }

    _sortedCountries = countries;
    _labelCache = labels;
    _cachedLocale = locale;
    _cachedTheme = countryTheme;
    _cacheValid = true;
    _recomputeVisibleCountries();
  }

  void _syncControllerTextForSelection() {
    final selected = _selectedCountry;
    if (selected == null) {
      return;
    }
    final label = _labelCache[selected.alpha2] ??
        _computeLabel(selected, _cachedLocale ?? context.currentLocale);
    if (_effectiveController.text != label) {
      _effectiveController.value = TextEditingValue(
        text: label,
        selection: TextSelection.collapsed(offset: label.length),
      );
    }
  }

  void _recomputeVisibleCountries() {
    if (!_isFiltering || !widget.enableFilter || _query.trim().isEmpty) {
      _visibleCountries = _sortedCountries;
    } else {
      final locale = _cachedLocale ?? context.currentLocale;
      final matcher = widget.filterMatcher ?? _cachedTheme?.filterMatcher;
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

  void _measureAndOpen() {
    if (!widget.enabled) return;

    final renderBox =
        _triggerKey.currentContext?.findRenderObject() as RenderBox?;
    final mediaQuery = MediaQuery.of(context);
    final screenHeight = mediaQuery.size.height;
    final viewInsets = mediaQuery.viewInsets;
    final padding = mediaQuery.padding;
    final desiredHeight = widget.menuHeight ?? 320.0;

    if (renderBox != null && renderBox.hasSize) {
      final topLeft = renderBox.localToGlobal(Offset.zero);
      final size = renderBox.size;
      _triggerWidth = widget.width ?? size.width;

      final spaceBelow = screenHeight -
          viewInsets.bottom -
          padding.bottom -
          (topLeft.dy + size.height) -
          8;
      final spaceAbove = topLeft.dy - padding.top - 8;

      if (spaceBelow >= desiredHeight || spaceBelow >= spaceAbove) {
        _openAbove = false;
        _maxOverlayHeight = math.max(96.0, math.min(desiredHeight, spaceBelow));
      } else {
        _openAbove = true;
        _maxOverlayHeight = math.max(96.0, math.min(desiredHeight, spaceAbove));
      }
    } else {
      _triggerWidth = widget.width ?? 240;
      _openAbove = false;
      _maxOverlayHeight = desiredHeight;
    }

    _isFiltering = false;
    _query = '';
    _recomputeVisibleCountries();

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
    if (restoreSelectionText && _selectedCountry != null) {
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
      _measureAndOpen();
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

  void _handleTextChanged(String text) {
    setState(() {
      _query = text;
      _isFiltering = true;
      _recomputeVisibleCountries();
      if (!widget.enableFilter && widget.enableSearch && text.trim().isNotEmpty) {
        final idx = _visibleCountries.indexWhere(
          (c) => c.matchesQuery(text, locale: _cachedLocale),
        );
        if (idx >= 0) {
          _highlightedIndex = idx;
          _scrollToIndex(idx);
        }
      }
    });

    if (!_isOpen && widget.enabled) {
      _measureAndOpen();
      setState(() {
        _query = text;
        _isFiltering = true;
        _recomputeVisibleCountries();
      });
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

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }

    if (event.logicalKey == LogicalKeyboardKey.escape && _isOpen) {
      _closeMenu();
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      if (!_isOpen) {
        _measureAndOpen();
        return KeyEventResult.handled;
      }
      if (_visibleCountries.isNotEmpty) {
        setState(() {
          _highlightedIndex =
              (_highlightedIndex + 1) % _visibleCountries.length;
        });
        _scrollToIndex(_highlightedIndex);
      }
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowUp && _isOpen) {
      if (_visibleCountries.isNotEmpty) {
        setState(() {
          _highlightedIndex = _highlightedIndex <= 0
              ? _visibleCountries.length - 1
              : _highlightedIndex - 1;
        });
        _scrollToIndex(_highlightedIndex);
      }
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.enter &&
        _isOpen &&
        _highlightedIndex >= 0 &&
        _highlightedIndex < _visibleCountries.length) {
      _selectCountry(_visibleCountries[_highlightedIndex]);
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  Widget _buildOverlay(BuildContext context) {
    final theme = Theme.of(context);
    final countryTheme = CountryWidgetTheme.maybeOf(context);
    final menuStyle =
        widget.menuStyle ?? theme.dropdownMenuTheme.menuStyle;
    final backgroundColor =
        menuStyle?.backgroundColor?.resolve(const {}) ??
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

    final offset = widget.alignmentOffset ?? Offset.zero;
    final followerOffset = _openAbove
        ? Offset(offset.dx, -4 + offset.dy)
        : Offset(offset.dx, 4 + offset.dy);

    final count = _visibleCountries.length;
    const verticalPadding = 8.0;
    final listHeight = count == 0
        ? math.min(_maxOverlayHeight, 72.0)
        : math.min(_maxOverlayHeight, count * widget.itemExtent + verticalPadding);

    return CompositedTransformFollower(
      link: _layerLink,
      showWhenUnlinked: false,
      targetAnchor: _openAbove ? Alignment.topLeft : Alignment.bottomLeft,
      followerAnchor: _openAbove ? Alignment.bottomLeft : Alignment.topLeft,
      offset: followerOffset,
      child: Align(
        alignment: _openAbove ? Alignment.bottomLeft : Alignment.topLeft,
        child: TapRegion(
          groupId: _tapRegionGroupId,
          onTapOutside: (_) {
            _closeMenu();
            _effectiveFocusNode.unfocus();
          },
          child: SizedBox(
            width: _triggerWidth > 0 ? _triggerWidth : null,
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
                          itemBuilder: (context, index) =>
                              _buildMenuItem(context, _visibleCountries[index], index),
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

    final label = _labelCache[country.alpha2] ??
        _computeLabel(country, _cachedLocale ?? context.currentLocale);

    return _MenuRow(
      enabled: true,
      selected: isSelected,
      highlighted: isHighlighted,
      leading: widget.showFlag
          ? CountryFlag(
              country: country,
              size: widget.flagSize,
              shape: widget.flagShape,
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
    final effectiveTrailing = IconButton(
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
              controller: _effectiveController,
              focusNode: _effectiveFocusNode,
              enabled: widget.enabled,
              readOnly: !widget.requestFocusOnTap || !widget.enableFilter,
              style: widget.textStyle,
              textAlign: widget.textAlign,
              decoration: decoration,
              onTap: () {
                if (!_isOpen) {
                  _measureAndOpen();
                }
              },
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

    return InkWell(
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
    );
  }
}
