import 'package:flutter/material.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_flag.dart';
import 'country_resolution_utils.dart';
import 'country_widget_theme.dart';

/// A builder to customize dropdown buttons.
///
/// Used by [CountryDropdownButton.itemBuilder] && [CountryDropdownButton.selectedItemBuilder].
typedef CountryDropdownButtonItemBuilder = Widget Function(
    BuildContext context, Country country);

/// Enum for pre-defined country dropdown layout types
enum CountryDropDownButtonType {
  name,
  callingCode,
  currency,
}

/// A Material Design button for selecting from a list of countries.
///
/// Supports custom [itemBuilder], [selectedItemBuilder], [favoriteCountries],
/// [excludedCountries], [sortByName], custom [comparator], and
/// [CountryWidgetTheme] defaults.
class CountryDropdownButton extends StatefulWidget {
  /// Creates a dropdown button.
  const CountryDropdownButton({
    super.key,
    this.selectableCountries = Countries.values,
    this.favoriteCountries,
    this.excludedCountries,
    this.sortByName = false,
    this.comparator,
    this.locale,
    this.initialCountry,
    required this.itemBuilder,
    this.onChanged,
    this.hint,
    this.disabledHint,
    this.onTap,
    this.selectedItemBuilder,
    this.elevation = 8,
    this.style,
    this.underline,
    this.icon,
    this.iconDisabledColor,
    this.iconEnabledColor,
    this.iconSize = 24,
    this.isDense = false,
    this.isExpanded = false,
    this.itemHeight = kMinInteractiveDimension,
    this.focusColor,
    this.focusNode,
    this.autofocus = false,
    this.dropdownColor,
    this.padding,
    this.menuMaxHeight,
    this.enableFeedback,
    this.alignment = AlignmentDirectional.centerStart,
    this.borderRadius,
  });

  /// Creates a pre-defined layout dropdown button with [CountryDropDownButtonType].
  factory CountryDropdownButton.predefined({
    Key? key,
    bool showFlagEmoji = true,
    bool showPlusSign = false,
    double? flagSize,
    CountryFlagShape? flagShape,
    CountryFlagDisplayMode? flagDisplayMode,
    CountryFlagBuilder? flagBuilder,
    required CountryDropDownButtonType type,
    Iterable<Country> selectableCountries = Countries.values,
    Iterable<Country>? favoriteCountries,
    Iterable<Country>? excludedCountries,
    bool sortByName = false,
    Comparator<Country>? comparator,
    Locale? locale,
    Country? initialCountry,
    ValueChanged<Country?>? onChanged,
    Widget? hint,
    Widget? disabledHint,
    VoidCallback? onTap,
    CountryDropdownButtonItemBuilder? selectedItemBuilder,
    int elevation = 0,
    TextStyle? style,
    Widget? underline,
    Widget? icon,
    Color? iconDisabledColor,
    Color? iconEnabledColor,
    double iconSize = 24,
    bool isDense = false,
    bool isExpanded = false,
    double itemHeight = kMinInteractiveDimension,
    Color? focusColor,
    FocusNode? focusNode,
    bool autofocus = false,
    Color? dropdownColor,
    EdgeInsetsGeometry? padding,
    double? menuMaxHeight,
    bool? enableFeedback,
    AlignmentGeometry alignment = AlignmentDirectional.centerStart,
    BorderRadius? borderRadius,
  }) =>
      CountryDropdownButton(
        key: key,
        selectableCountries: selectableCountries,
        favoriteCountries: favoriteCountries,
        excludedCountries: excludedCountries,
        sortByName: sortByName,
        comparator: comparator,
        locale: locale,
        initialCountry: initialCountry,
        itemBuilder: (context, country) {
          final effectiveLocale = locale ?? context.currentLocale;
          final countryTheme = CountryWidgetTheme.maybeOf(context);
          final labelText = switch (type) {
            CountryDropDownButtonType.name =>
              country.isoLocalizedShortNameOrDefault(effectiveLocale),
            CountryDropDownButtonType.callingCode =>
              showPlusSign ? country.dialCode : country.countryCode,
            CountryDropDownButtonType.currency => country.currencyCode,
          };

          final labelWidget = Text(labelText, overflow: TextOverflow.ellipsis);

          if (!showFlagEmoji) {
            return labelWidget;
          }

          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CountryFlag(
                country: country,
                size: flagSize ?? countryTheme?.flagSize ?? 20,
                shape: flagShape,
                displayMode: flagDisplayMode,
                includeSemantics: type != CountryDropDownButtonType.name,
                locale: effectiveLocale,
                builder: flagBuilder,
              ),
              const SizedBox(width: 8),
              if (isExpanded) Flexible(child: labelWidget) else labelWidget,
            ],
          );
        },
        onChanged: onChanged,
        hint: hint,
        disabledHint: disabledHint,
        onTap: onTap,
        selectedItemBuilder: selectedItemBuilder,
        elevation: elevation,
        style: style,
        underline: underline,
        icon: icon,
        iconDisabledColor: iconDisabledColor,
        iconEnabledColor: iconEnabledColor,
        iconSize: iconSize,
        isDense: isDense,
        isExpanded: isExpanded,
        itemHeight: itemHeight,
        focusColor: focusColor,
        focusNode: focusNode,
        autofocus: autofocus,
        dropdownColor: dropdownColor,
        padding: padding,
        menuMaxHeight: menuMaxHeight,
        enableFeedback: enableFeedback,
        alignment: alignment,
        borderRadius: borderRadius,
      );

  /// The list of countries the user can select.
  final Iterable<Country> selectableCountries;

  /// Optional countries pinned at the top of the dropdown list.
  final Iterable<Country>? favoriteCountries;

  /// Optional countries excluded from the dropdown list.
  final Iterable<Country>? excludedCountries;

  /// Whether to sort items alphabetically by localized short name.
  final bool sortByName;

  /// Optional custom comparator for ordering dropdown items.
  final Comparator<Country>? comparator;

  /// Optional [Locale] override for sorting and predefined names.
  final Locale? locale;

  /// The value of the initial selected [DropdownMenuItem].
  final Country? initialCountry;

  /// Builder for each menu item widget.
  final CountryDropdownButtonItemBuilder itemBuilder;

  /// Called when the user selects an item.
  final ValueChanged<Country?>? onChanged;

  /// A placeholder widget displayed when no country is selected.
  final Widget? hint;

  /// A preferred placeholder widget displayed when the dropdown is disabled.
  final Widget? disabledHint;

  /// Called when the dropdown button is tapped.
  final VoidCallback? onTap;

  /// Optional builder for customizing how the selected item appears in the button.
  final CountryDropdownButtonItemBuilder? selectedItemBuilder;

  /// Elevation of the dropdown menu.
  final int elevation;

  /// Text style for the button and menu items.
  final TextStyle? style;

  /// Widget used for drawing the button's underline.
  final Widget? underline;

  /// Widget used for the dropdown arrow icon.
  final Widget? icon;

  /// Icon color when disabled.
  final Color? iconDisabledColor;

  /// Icon color when enabled.
  final Color? iconEnabledColor;

  /// Size of the dropdown arrow icon.
  final double iconSize;

  /// Reduces the button's height.
  final bool isDense;

  /// Expands the inner contents horizontally to fill its parent.
  final bool isExpanded;

  /// Menu item height.
  final double? itemHeight;

  /// Focus highlight color.
  final Color? focusColor;

  /// Focus node for keyboard focus management.
  final FocusNode? focusNode;

  /// Whether the dropdown should request focus automatically.
  final bool autofocus;

  /// Background color of the dropdown menu.
  final Color? dropdownColor;

  /// Padding around the visible portion of the dropdown button.
  final EdgeInsetsGeometry? padding;

  /// Maximum height of the dropdown menu.
  final double? menuMaxHeight;

  /// Whether gestures provide acoustic/haptic feedback.
  final bool? enableFeedback;

  /// Alignment of the hint or selected item inside the button.
  final AlignmentGeometry alignment;

  /// Corner radii of the dropdown menu.
  final BorderRadius? borderRadius;

  @override
  State<CountryDropdownButton> createState() => _CountryDropdownButtonState();
}

class _CountryDropdownButtonState extends State<CountryDropdownButton> {
  Country? selectedCountry;
  List<Country> _resolvedCountries = const [];
  Locale? _cachedLocale;
  List<String> _cachedSelectable = const [];
  List<String> _cachedExcluded = const [];
  List<String> _cachedFavorites = const [];
  Comparator<Country>? _cachedComparator;
  bool _cacheValid = false;

  @override
  void initState() {
    super.initState();
    selectedCountry = widget.initialCountry;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncCountryCacheIfNeeded();
  }

  @override
  void didUpdateWidget(covariant CountryDropdownButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCountry?.alpha2 != oldWidget.initialCountry?.alpha2) {
      selectedCountry = widget.initialCountry;
    }
    _syncCountryCacheIfNeeded(
      forceRebuild: widget.sortByName != oldWidget.sortByName,
    );
  }

  void _syncCountryCacheIfNeeded({bool forceRebuild = false}) {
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

    final changed = forceRebuild ||
        !_cacheValid ||
        _cachedLocale != locale ||
        _cachedComparator != nextComparator ||
        !alpha2ListsEqual(_cachedSelectable, nextSelectable) ||
        !alpha2ListsEqual(_cachedExcluded, nextExcluded) ||
        !alpha2ListsEqual(_cachedFavorites, nextFavorites);

    if (!changed) return;

    _resolvedCountries = resolveCountryList(
      selectableCountries: widget.selectableCountries,
      excludedCountries: widget.excludedCountries,
      favoriteCountries: widget.favoriteCountries,
      sortByName: widget.sortByName,
      comparator: widget.comparator,
      locale: locale,
      countryTheme: countryTheme,
    );
    _cachedLocale = locale;
    _cachedSelectable = nextSelectable;
    _cachedExcluded = nextExcluded;
    _cachedFavorites = nextFavorites;
    _cachedComparator = nextComparator;
    _cacheValid = true;
  }

  @override
  Widget build(BuildContext context) {
    final onChanged = widget.onChanged;
    final selectedItemBuilder = widget.selectedItemBuilder;
    final countries = _resolvedCountries;
    Country? effectiveValue;
    if (selectedCountry != null) {
      for (final country in countries) {
        if (country.alpha2 == selectedCountry!.alpha2) {
          effectiveValue = country;
          break;
        }
      }
    }

    return DropdownButton<Country>(
      items: [
        for (final country in countries)
          DropdownMenuItem(
            value: country,
            child: widget.itemBuilder(context, country),
          ),
      ],
      value: effectiveValue,
      onChanged: onChanged == null
          ? null
          : (value) {
              setState(() {
                selectedCountry = value;
              });
              onChanged(value);
            },
      selectedItemBuilder: selectedItemBuilder == null
          ? null
          : (context) => [
                for (final country in countries)
                  selectedItemBuilder(context, country)
              ],
      hint: widget.hint,
      disabledHint: widget.disabledHint,
      onTap: widget.onTap,
      elevation: widget.elevation,
      style: widget.style,
      underline: widget.underline,
      icon: widget.icon,
      iconDisabledColor: widget.iconDisabledColor,
      iconEnabledColor: widget.iconEnabledColor,
      iconSize: widget.iconSize,
      isDense: widget.isDense,
      isExpanded: widget.isExpanded,
      itemHeight: widget.itemHeight,
      focusColor: widget.focusColor,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      dropdownColor: widget.dropdownColor,
      menuMaxHeight: widget.menuMaxHeight,
      enableFeedback: widget.enableFeedback,
      alignment: widget.alignment,
      borderRadius: widget.borderRadius,
      padding: widget.padding,
    );
  }
}
