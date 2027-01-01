import 'package:flutter/material.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_chip.dart';
import 'country_flag.dart';
import 'country_widget_theme.dart';

/// Layout strategies supported by [CountryChipList].
enum CountryChipListLayout {
  /// Wraps chips across multiple lines and automatically collapses overflow
  /// beyond [CountryChipList.maxVisibleChips] into a `+N more` chip so large
  /// selections (e.g. all 249 countries) stay responsive on add/remove.
  wrap,

  /// Renders chips in a virtualized single-line horizontal [ListView.separated]
  /// with O(1) build cost regardless of how many countries are selected.
  horizontal,
}

/// Builder for customizing the overflow / expand chip shown in
/// [CountryChipListLayout.wrap] when more than `maxVisibleChips` are present.
typedef CountryChipOverflowBuilder = Widget Function(
  BuildContext context,
  int remainingCount,
  bool isExpanded,
  VoidCallback onToggle,
);

/// A high-performance widget for displaying collections of [CountryChip]s
/// (from a few countries up to all 249 countries) without frame drops when
/// adding or removing items.
///
/// - In [CountryChipListLayout.horizontal] mode, uses a lazily virtualized
///   [ListView.separated] so only on-screen chips are built.
/// - In [CountryChipListLayout.wrap] mode, caps rendered chips to
///   [maxVisibleChips] (default `12`) with an interactive `+N more` /
///   `Show less` toggle so adding/removing chips stays instant even when all
///   countries are selected.
class CountryChipList extends StatefulWidget {
  /// Creates a [CountryChipList].
  const CountryChipList({
    super.key,
    required this.countries,
    this.layout = CountryChipListLayout.wrap,
    this.maxVisibleChips = 12,
    this.expandable = true,
    this.initiallyExpanded = false,
    this.onOverflowPressed,
    this.overflowChipBuilder,
    this.collapseLabel = 'Show less',
    this.labelType = CountryChipLabelType.name,
    this.showFlag = true,
    this.flagSize = 16,
    this.flagShape,
    this.forceAlpha2Badge,
    this.flagBuilder,
    this.chipBuilder,
    this.selectedCountries,
    this.onPressed,
    this.onSelected,
    this.onDeleted,
    this.deleteIcon,
    this.backgroundColor,
    this.selectedColor,
    this.side,
    this.shape,
    this.labelStyle,
    this.spacing = 8,
    this.runSpacing = 8,
    this.height = 44,
    this.padding,
    this.scrollController,
    this.physics,
    this.emptyBuilder,
    this.locale,
  });

  /// Countries to display as chips.
  final Iterable<Country> countries;

  /// Layout mode ([CountryChipListLayout.wrap] or
  /// [CountryChipListLayout.horizontal]).
  final CountryChipListLayout layout;

  /// Maximum number of chips rendered before collapsing into a `+N more` chip
  /// in [CountryChipListLayout.wrap] mode.
  ///
  /// Set to `null` to render every chip without collapsing. Ignored in
  /// [CountryChipListLayout.horizontal] mode, which is already virtualized.
  final int? maxVisibleChips;

  /// Whether tapping the default `+N more` chip expands/collapses the list
  /// when [onOverflowPressed] is `null`.
  final bool expandable;

  /// Whether wrap mode starts expanded.
  final bool initiallyExpanded;

  /// Optional callback invoked when the `+N more` chip is tapped instead of
  /// expanding inline (for example, to open [showCountryMultiPickerBottomSheet]).
  final VoidCallback? onOverflowPressed;

  /// Custom builder for the `+N more` / `Show less` overflow chip.
  final CountryChipOverflowBuilder? overflowChipBuilder;

  /// Label shown on the collapse chip when expanded in wrap mode.
  final String collapseLabel;

  /// Label format used for default [CountryChip] items.
  final CountryChipLabelType labelType;

  /// Whether to show [CountryFlag] on each chip.
  final bool showFlag;

  /// Flag size on each chip.
  final double flagSize;

  /// Optional flag shape override.
  final CountryFlagShape? flagShape;

  /// Optional alpha-2 badge override.
  final bool? forceAlpha2Badge;

  /// Optional custom flag builder.
  final CountryFlagBuilder? flagBuilder;

  /// Completely custom chip builder for each [Country].
  final CountryWidgetBuilder? chipBuilder;

  /// Optional set of currently selected countries (used with [onSelected]).
  final Iterable<Country>? selectedCountries;

  /// Called when a chip is tapped.
  final ValueChanged<Country>? onPressed;

  /// Called when a chip's selection state is toggled.
  final void Function(Country country, bool selected)? onSelected;

  /// Called when a chip's delete button is tapped.
  final ValueChanged<Country>? onDeleted;

  /// Custom delete icon for each chip.
  final Widget? deleteIcon;

  /// Background color for each chip.
  final Color? backgroundColor;

  /// Selected background color for each chip.
  final Color? selectedColor;

  /// Border side for each chip.
  final BorderSide? side;

  /// Shape for each chip.
  final OutlinedBorder? shape;

  /// Text style for chip labels.
  final TextStyle? labelStyle;

  /// Horizontal spacing between chips.
  final double spacing;

  /// Vertical spacing between lines in [CountryChipListLayout.wrap] mode.
  final double runSpacing;

  /// Fixed height of the horizontal strip in [CountryChipListLayout.horizontal]
  /// mode.
  final double height;

  /// Optional outer padding.
  final EdgeInsetsGeometry? padding;

  /// Optional [ScrollController] for [CountryChipListLayout.horizontal] mode.
  final ScrollController? scrollController;

  /// Optional [ScrollPhysics] for [CountryChipListLayout.horizontal] mode.
  final ScrollPhysics? physics;

  /// Optional widget rendered when [countries] is empty.
  final WidgetBuilder? emptyBuilder;

  /// Optional [Locale] override.
  final Locale? locale;

  @override
  State<CountryChipList> createState() => _CountryChipListState();
}

class _CountryChipListState extends State<CountryChipList> {
  late bool _expanded;
  Locale? _cachedLocale;
  final Map<String, String> _labelCache = <String, String>{};

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  String _labelFor(Country country, Locale locale) {
    if (_cachedLocale != locale) {
      _labelCache.clear();
      _cachedLocale = locale;
    }
    return switch (widget.labelType) {
      CountryChipLabelType.name => _labelCache.putIfAbsent(
          country.alpha2,
          () => country.isoLocalizedShortNameOrDefault(locale),
        ),
      CountryChipLabelType.callingCode => country.dialCode,
      CountryChipLabelType.currency => country.currencyCode,
      CountryChipLabelType.alpha2 => country.alpha2,
      CountryChipLabelType.alpha3 => country.alpha3,
    };
  }

  Widget _buildChip(
    BuildContext context,
    Country country,
    Locale locale,
    Set<String>? selectedSet,
  ) {
    if (widget.chipBuilder != null) {
      return KeyedSubtree(
        key: ValueKey<String>(country.alpha2),
        child: widget.chipBuilder!(context, country),
      );
    }

    final isSelected = selectedSet?.contains(country.alpha2) ?? false;
    return CountryChip(
      key: ValueKey<String>(country.alpha2),
      country: country,
      labelType: widget.labelType,
      precomputedLabel: _labelFor(country, locale),
      showFlag: widget.showFlag,
      flagSize: widget.flagSize,
      flagShape: widget.flagShape,
      forceAlpha2Badge: widget.forceAlpha2Badge,
      flagBuilder: widget.flagBuilder,
      selected: isSelected,
      onPressed:
          widget.onPressed != null ? () => widget.onPressed!(country) : null,
      onSelected: widget.onSelected != null
          ? (value) => widget.onSelected!(country, value)
          : null,
      onDeleted:
          widget.onDeleted != null ? () => widget.onDeleted!(country) : null,
      deleteIcon: widget.deleteIcon,
      backgroundColor: widget.backgroundColor,
      selectedColor: widget.selectedColor,
      side: widget.side,
      shape: widget.shape,
      labelStyle: widget.labelStyle,
      locale: locale,
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = widget.countries is List<Country>
        ? widget.countries as List<Country>
        : widget.countries.toList(growable: false);

    if (list.isEmpty) {
      return widget.emptyBuilder?.call(context) ?? const SizedBox.shrink();
    }

    final locale = widget.locale ?? context.currentLocale;
    final selectedSet = widget.selectedCountries == null
        ? null
        : {for (final c in widget.selectedCountries!) c.alpha2};

    if (widget.layout == CountryChipListLayout.horizontal) {
      return RepaintBoundary(
        child: SizedBox(
          height: widget.height,
          child: ListView.separated(
            controller: widget.scrollController,
            physics: widget.physics,
            padding: widget.padding,
            scrollDirection: Axis.horizontal,
            itemCount: list.length,
            separatorBuilder: (_, __) => SizedBox(width: widget.spacing),
            itemBuilder: (context, index) =>
                _buildChip(context, list[index], locale, selectedSet),
          ),
        ),
      );
    }

    final cap = widget.maxVisibleChips;
    final hasOverflow = cap != null && list.length > cap;
    final showAll = !hasOverflow || _expanded;
    final visibleCount = showAll ? list.length : cap;
    final remaining = list.length - visibleCount;

    void handleOverflowTap() {
      if (widget.onOverflowPressed != null) {
        widget.onOverflowPressed!();
      } else if (widget.expandable) {
        setState(() => _expanded = !_expanded);
      }
    }

    Widget? overflowChip;
    if (hasOverflow) {
      if (widget.overflowChipBuilder != null) {
        overflowChip = widget.overflowChipBuilder!(
          context,
          remaining,
          _expanded,
          handleOverflowTap,
        );
      } else if (_expanded && widget.expandable) {
        overflowChip = ActionChip(
          key: const ValueKey<String>('__country_chip_collapse__'),
          label: Text(widget.collapseLabel),
          onPressed: handleOverflowTap,
        );
      } else {
        overflowChip = ActionChip(
          key: const ValueKey<String>('__country_chip_overflow__'),
          label: Text('+$remaining more'),
          onPressed: (widget.onOverflowPressed != null || widget.expandable)
              ? handleOverflowTap
              : null,
        );
      }
    }

    Widget content = RepaintBoundary(
      child: Wrap(
        spacing: widget.spacing,
        runSpacing: widget.runSpacing,
        children: [
          for (var i = 0; i < visibleCount; i++)
            _buildChip(context, list[i], locale, selectedSet),
          if (overflowChip != null) overflowChip,
        ],
      ),
    );

    if (widget.padding != null) {
      content = Padding(padding: widget.padding!, child: content);
    }
    return content;
  }
}
