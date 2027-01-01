import 'package:flutter/material.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_flag.dart';
import 'country_picker_form_field.dart';

/// Builder returning a widget for a [Country].
typedef CountryWidgetBuilder = Widget Function(
  BuildContext context,
  Country country,
);

/// Builder returning a string label for a [Country].
typedef CountryLabelBuilder = String Function(
  BuildContext context,
  Country country,
);

/// Builder returning a custom flag widget for a [Country] (for example, SVG or
/// image flags from another package).
typedef CountryFlagBuilder = Widget Function(
  BuildContext context,
  Country country,
);

/// Builder for customizing rows inside [CountryPicker].
typedef CountryPickerItemBuilder = Widget Function(
  BuildContext context,
  Country country,
  bool isSelected,
);

/// Builder for customizing rows inside [CountryMultiPicker].
typedef CountryMultiPickerItemBuilder = Widget Function(
  BuildContext context,
  Country country,
  bool isSelected,
  bool isDisabled,
  VoidCallback? onToggle,
);

/// Builder for customizing section headers (e.g. Popular / All countries).
typedef CountrySectionHeaderBuilder = Widget Function(
  BuildContext context,
  String title,
);

/// Builder for completely replacing the search input in country pickers.
typedef CountrySearchFieldBuilder = Widget Function(
  BuildContext context,
  TextEditingController controller,
  ValueChanged<String> onChanged,
  VoidCallback onClear,
);

/// Custom predicate used to filter countries by a search [query].
typedef CountryFilterMatcher = bool Function(
  Country country,
  String query,
  Locale locale,
);

/// Builder for customizing the interactive dial-code prefix button in
/// [CountryPhoneNumberField].
typedef CountryPhonePrefixBuilder = Widget Function(
  BuildContext context,
  Country country,
  VoidCallback? onTap,
);

/// Builder for launching a custom country picker route, sheet, or dialog.
typedef CountryPickerLauncher = Future<Country?> Function(
  BuildContext context,
  Country? currentCountry,
);

/// Builder for customizing the selection summary label in [CountryMultiPicker].
typedef CountryMultiPickerSummaryBuilder = Widget Function(
  BuildContext context,
  List<Country> selectedCountries,
  int? maxSelections,
);

/// Builder for customizing the confirm button in [CountryMultiPicker].
typedef CountryMultiPickerConfirmBuilder = Widget Function(
  BuildContext context,
  List<Country> selectedCountries,
  VoidCallback onConfirm,
);

/// Builder for customizing selected country chips in [CountryMultiPicker].
typedef CountryMultiPickerChipBuilder = Widget Function(
  BuildContext context,
  Country country,
  VoidCallback onRemove,
);

/// App-wide theme extension for customizing defaults across all widgets in
/// `flutter_country_widget`.
///
/// Register once in `ThemeData.extensions`:
/// ```dart
/// MaterialApp(
///   theme: ThemeData(
///     extensions: const [
///       CountryWidgetTheme(
///         favoriteCountries: [Countries.usa, Countries.gbr, Countries.hkg],
///         flagShape: CountryFlagShape.roundedRectangle,
///         pickerMode: CountryPickerMode.dialog,
///       ),
///     ],
///   ),
/// )
/// ```
///
/// Every parameter passed directly to an individual widget overrides the
/// corresponding value from [CountryWidgetTheme].
///
/// For optimal [operator ==] stability across rebuilds, prefer `const` widgets
/// for [selectedIcon] and top-level/static function tear-offs for builder and
/// callback properties.
@immutable
class CountryWidgetTheme extends ThemeExtension<CountryWidgetTheme> {
  /// Creates a [CountryWidgetTheme].
  const CountryWidgetTheme({
    this.favoriteCountries,
    this.excludedCountries,
    this.pickerMode,
    this.flagDisplayMode,
    this.flagShape,
    this.flagSize,
    this.flagBackgroundColor,
    this.flagBorder,
    this.flagBorderRadius,
    this.forceAlpha2Badge,
    this.useAlpha2BadgeOnWindows,
    this.flagBuilder,
    this.searchHintText,
    this.searchDecoration,
    this.searchFieldBuilder,
    this.searchPadding,
    this.searchTextStyle,
    this.emptyResultsText,
    this.emptyBuilder,
    this.favoriteSectionTitle,
    this.allSectionTitle,
    this.sectionHeaderStyle,
    this.sectionHeaderBuilder,
    this.pickerTitleStyle,
    this.itemTitleStyle,
    this.itemSubtitleStyle,
    this.itemTrailingStyle,
    this.selectedTileColor,
    this.tileColor,
    this.selectedIcon,
    this.itemContentPadding,
    this.pickerBackgroundColor,
    this.pickerShape,
    this.showDragHandle,
    this.confirmButtonText,
    this.confirmButtonStyle,
    this.clearAllText,
    this.selectAllText,
    this.invalidPhoneLengthMessage,
    this.postalCodeRequiredMessage,
    this.invalidPostalCodeMessage,
    this.filterMatcher,
    this.comparator,
  }) : assert(flagSize == null || flagSize > 0, 'flagSize must be positive');

  /// Default pinned favorite countries across pickers and dropdowns.
  final Iterable<Country>? favoriteCountries;

  /// Default excluded countries across pickers and dropdowns.
  final Iterable<Country>? excludedCountries;

  /// Default presentation mode for picker fields ([CountryPickerMode.bottomSheet]
  /// or [CountryPickerMode.dialog]).
  final CountryPickerMode? pickerMode;

  /// Default rendering mode for [CountryFlag] (defaults to
  /// [CountryFlagDisplayMode.vector] for full Web/Desktop/Mobile support).
  final CountryFlagDisplayMode? flagDisplayMode;

  /// Default visual shape for [CountryFlag].
  final CountryFlagShape? flagShape;

  /// Default flag size for [CountryFlag].
  final double? flagSize;

  /// Default background color for shaped or alpha-2 badge [CountryFlag].
  final Color? flagBackgroundColor;

  /// Default border for shaped or alpha-2 badge [CountryFlag].
  final BoxBorder? flagBorder;

  /// Default border radius for rounded-rectangle [CountryFlag].
  final BorderRadiusGeometry? flagBorderRadius;

  /// Default value for [CountryFlag.forceAlpha2Badge].
  final bool? forceAlpha2Badge;

  /// Default value for [CountryFlag.useAlpha2BadgeOnWindows].
  final bool? useAlpha2BadgeOnWindows;

  /// Global custom flag widget builder (e.g. for SVG/image flags).
  final CountryFlagBuilder? flagBuilder;

  /// Default hint text for picker search inputs.
  final String? searchHintText;

  /// Default [InputDecoration] for picker search inputs.
  final InputDecoration? searchDecoration;

  /// Global custom search bar builder for pickers.
  final CountrySearchFieldBuilder? searchFieldBuilder;

  /// Default outer padding around picker search inputs.
  final EdgeInsetsGeometry? searchPadding;

  /// Default text style for picker search inputs.
  final TextStyle? searchTextStyle;

  /// Default message shown when search yields no countries.
  final String? emptyResultsText;

  /// Global custom empty-state builder for pickers.
  final WidgetBuilder? emptyBuilder;

  /// Default section header text above favorite countries.
  final String? favoriteSectionTitle;

  /// Default section header text above non-favorite countries.
  final String? allSectionTitle;

  /// Default text style for picker section headers.
  final TextStyle? sectionHeaderStyle;

  /// Global custom section header builder for pickers.
  final CountrySectionHeaderBuilder? sectionHeaderBuilder;

  /// Default text style for bottom-sheet and dialog picker titles.
  final TextStyle? pickerTitleStyle;

  /// Default title text style for picker rows.
  final TextStyle? itemTitleStyle;

  /// Default subtitle text style for picker rows.
  final TextStyle? itemSubtitleStyle;

  /// Default trailing text style for picker rows.
  final TextStyle? itemTrailingStyle;

  /// Default background color for selected picker rows.
  final Color? selectedTileColor;

  /// Default background color for unselected picker rows.
  final Color? tileColor;

  /// Default trailing checkmark widget for selected rows in [CountryPicker].
  final Widget? selectedIcon;

  /// Default content padding for picker rows.
  final EdgeInsetsGeometry? itemContentPadding;

  /// Default background color for bottom-sheet and dialog pickers.
  final Color? pickerBackgroundColor;

  /// Default shape for bottom-sheet and dialog pickers.
  final ShapeBorder? pickerShape;

  /// Default `showDragHandle` for modal bottom-sheet pickers.
  final bool? showDragHandle;

  /// Default confirm button label for [CountryMultiPicker].
  final String? confirmButtonText;

  /// Default confirm button style for [CountryMultiPicker].
  final ButtonStyle? confirmButtonStyle;

  /// Default clear-all button label for [CountryMultiPicker].
  final String? clearAllText;

  /// Default select-all button label for [CountryMultiPicker].
  final String? selectAllText;

  /// Default length-validation error message for [CountryPhoneNumberField].
  final String? invalidPhoneLengthMessage;

  /// Default required-validation error message for [CountryPostalCodeField].
  final String? postalCodeRequiredMessage;

  /// Default format-validation error message for [CountryPostalCodeField].
  final String? invalidPostalCodeMessage;

  /// Global custom search filter matcher.
  final CountryFilterMatcher? filterMatcher;

  /// Global custom country sort comparator.
  final Comparator<Country>? comparator;

  /// Retrieves the nearest [CountryWidgetTheme] from [Theme.of(context)], or
  /// `null` if none has been registered.
  static CountryWidgetTheme? maybeOf(BuildContext context) {
    return Theme.of(context).extension<CountryWidgetTheme>();
  }

  /// Retrieves the nearest [CountryWidgetTheme], returning an empty
  /// [CountryWidgetTheme] when none has been registered.
  static CountryWidgetTheme of(BuildContext context) {
    return maybeOf(context) ?? const CountryWidgetTheme();
  }

  @override
  CountryWidgetTheme copyWith({
    Iterable<Country>? favoriteCountries,
    Iterable<Country>? excludedCountries,
    CountryPickerMode? pickerMode,
    CountryFlagDisplayMode? flagDisplayMode,
    CountryFlagShape? flagShape,
    double? flagSize,
    Color? flagBackgroundColor,
    BoxBorder? flagBorder,
    BorderRadiusGeometry? flagBorderRadius,
    bool? forceAlpha2Badge,
    bool? useAlpha2BadgeOnWindows,
    CountryFlagBuilder? flagBuilder,
    String? searchHintText,
    InputDecoration? searchDecoration,
    CountrySearchFieldBuilder? searchFieldBuilder,
    EdgeInsetsGeometry? searchPadding,
    TextStyle? searchTextStyle,
    String? emptyResultsText,
    WidgetBuilder? emptyBuilder,
    String? favoriteSectionTitle,
    String? allSectionTitle,
    TextStyle? sectionHeaderStyle,
    CountrySectionHeaderBuilder? sectionHeaderBuilder,
    TextStyle? pickerTitleStyle,
    TextStyle? itemTitleStyle,
    TextStyle? itemSubtitleStyle,
    TextStyle? itemTrailingStyle,
    Color? selectedTileColor,
    Color? tileColor,
    Widget? selectedIcon,
    EdgeInsetsGeometry? itemContentPadding,
    Color? pickerBackgroundColor,
    ShapeBorder? pickerShape,
    bool? showDragHandle,
    String? confirmButtonText,
    ButtonStyle? confirmButtonStyle,
    String? clearAllText,
    String? selectAllText,
    String? invalidPhoneLengthMessage,
    String? postalCodeRequiredMessage,
    String? invalidPostalCodeMessage,
    CountryFilterMatcher? filterMatcher,
    Comparator<Country>? comparator,
  }) {
    return CountryWidgetTheme(
      favoriteCountries: favoriteCountries ?? this.favoriteCountries,
      excludedCountries: excludedCountries ?? this.excludedCountries,
      pickerMode: pickerMode ?? this.pickerMode,
      flagDisplayMode: flagDisplayMode ?? this.flagDisplayMode,
      flagShape: flagShape ?? this.flagShape,
      flagSize: flagSize ?? this.flagSize,
      flagBackgroundColor: flagBackgroundColor ?? this.flagBackgroundColor,
      flagBorder: flagBorder ?? this.flagBorder,
      flagBorderRadius: flagBorderRadius ?? this.flagBorderRadius,
      forceAlpha2Badge: forceAlpha2Badge ?? this.forceAlpha2Badge,
      useAlpha2BadgeOnWindows:
          useAlpha2BadgeOnWindows ?? this.useAlpha2BadgeOnWindows,
      flagBuilder: flagBuilder ?? this.flagBuilder,
      searchHintText: searchHintText ?? this.searchHintText,
      searchDecoration: searchDecoration ?? this.searchDecoration,
      searchFieldBuilder: searchFieldBuilder ?? this.searchFieldBuilder,
      searchPadding: searchPadding ?? this.searchPadding,
      searchTextStyle: searchTextStyle ?? this.searchTextStyle,
      emptyResultsText: emptyResultsText ?? this.emptyResultsText,
      emptyBuilder: emptyBuilder ?? this.emptyBuilder,
      favoriteSectionTitle: favoriteSectionTitle ?? this.favoriteSectionTitle,
      allSectionTitle: allSectionTitle ?? this.allSectionTitle,
      sectionHeaderStyle: sectionHeaderStyle ?? this.sectionHeaderStyle,
      sectionHeaderBuilder: sectionHeaderBuilder ?? this.sectionHeaderBuilder,
      pickerTitleStyle: pickerTitleStyle ?? this.pickerTitleStyle,
      itemTitleStyle: itemTitleStyle ?? this.itemTitleStyle,
      itemSubtitleStyle: itemSubtitleStyle ?? this.itemSubtitleStyle,
      itemTrailingStyle: itemTrailingStyle ?? this.itemTrailingStyle,
      selectedTileColor: selectedTileColor ?? this.selectedTileColor,
      tileColor: tileColor ?? this.tileColor,
      selectedIcon: selectedIcon ?? this.selectedIcon,
      itemContentPadding: itemContentPadding ?? this.itemContentPadding,
      pickerBackgroundColor:
          pickerBackgroundColor ?? this.pickerBackgroundColor,
      pickerShape: pickerShape ?? this.pickerShape,
      showDragHandle: showDragHandle ?? this.showDragHandle,
      confirmButtonText: confirmButtonText ?? this.confirmButtonText,
      confirmButtonStyle: confirmButtonStyle ?? this.confirmButtonStyle,
      clearAllText: clearAllText ?? this.clearAllText,
      selectAllText: selectAllText ?? this.selectAllText,
      invalidPhoneLengthMessage:
          invalidPhoneLengthMessage ?? this.invalidPhoneLengthMessage,
      postalCodeRequiredMessage:
          postalCodeRequiredMessage ?? this.postalCodeRequiredMessage,
      invalidPostalCodeMessage:
          invalidPostalCodeMessage ?? this.invalidPostalCodeMessage,
      filterMatcher: filterMatcher ?? this.filterMatcher,
      comparator: comparator ?? this.comparator,
    );
  }

  @override
  CountryWidgetTheme lerp(
    ThemeExtension<CountryWidgetTheme>? other,
    double t,
  ) {
    if (other is! CountryWidgetTheme) return this;
    return CountryWidgetTheme(
      favoriteCountries: t < 0.5 ? favoriteCountries : other.favoriteCountries,
      excludedCountries: t < 0.5 ? excludedCountries : other.excludedCountries,
      pickerMode: t < 0.5 ? pickerMode : other.pickerMode,
      flagDisplayMode: t < 0.5 ? flagDisplayMode : other.flagDisplayMode,
      flagShape: t < 0.5 ? flagShape : other.flagShape,
      flagSize: _lerpDouble(flagSize, other.flagSize, t),
      flagBackgroundColor:
          Color.lerp(flagBackgroundColor, other.flagBackgroundColor, t),
      flagBorder: BoxBorder.lerp(flagBorder, other.flagBorder, t),
      flagBorderRadius:
          BorderRadiusGeometry.lerp(flagBorderRadius, other.flagBorderRadius, t),
      forceAlpha2Badge: t < 0.5 ? forceAlpha2Badge : other.forceAlpha2Badge,
      useAlpha2BadgeOnWindows: t < 0.5
          ? useAlpha2BadgeOnWindows
          : other.useAlpha2BadgeOnWindows,
      flagBuilder: t < 0.5 ? flagBuilder : other.flagBuilder,
      searchHintText: t < 0.5 ? searchHintText : other.searchHintText,
      searchDecoration: t < 0.5 ? searchDecoration : other.searchDecoration,
      searchFieldBuilder:
          t < 0.5 ? searchFieldBuilder : other.searchFieldBuilder,
      searchPadding: EdgeInsetsGeometry.lerp(searchPadding, other.searchPadding, t),
      searchTextStyle: TextStyle.lerp(searchTextStyle, other.searchTextStyle, t),
      emptyResultsText: t < 0.5 ? emptyResultsText : other.emptyResultsText,
      emptyBuilder: t < 0.5 ? emptyBuilder : other.emptyBuilder,
      favoriteSectionTitle:
          t < 0.5 ? favoriteSectionTitle : other.favoriteSectionTitle,
      allSectionTitle: t < 0.5 ? allSectionTitle : other.allSectionTitle,
      sectionHeaderStyle:
          TextStyle.lerp(sectionHeaderStyle, other.sectionHeaderStyle, t),
      sectionHeaderBuilder:
          t < 0.5 ? sectionHeaderBuilder : other.sectionHeaderBuilder,
      pickerTitleStyle:
          TextStyle.lerp(pickerTitleStyle, other.pickerTitleStyle, t),
      itemTitleStyle: TextStyle.lerp(itemTitleStyle, other.itemTitleStyle, t),
      itemSubtitleStyle:
          TextStyle.lerp(itemSubtitleStyle, other.itemSubtitleStyle, t),
      itemTrailingStyle:
          TextStyle.lerp(itemTrailingStyle, other.itemTrailingStyle, t),
      selectedTileColor:
          Color.lerp(selectedTileColor, other.selectedTileColor, t),
      tileColor: Color.lerp(tileColor, other.tileColor, t),
      selectedIcon: t < 0.5 ? selectedIcon : other.selectedIcon,
      itemContentPadding: EdgeInsetsGeometry.lerp(
        itemContentPadding,
        other.itemContentPadding,
        t,
      ),
      pickerBackgroundColor:
          Color.lerp(pickerBackgroundColor, other.pickerBackgroundColor, t),
      pickerShape: ShapeBorder.lerp(pickerShape, other.pickerShape, t),
      showDragHandle: t < 0.5 ? showDragHandle : other.showDragHandle,
      confirmButtonText: t < 0.5 ? confirmButtonText : other.confirmButtonText,
      confirmButtonStyle:
          ButtonStyle.lerp(confirmButtonStyle, other.confirmButtonStyle, t),
      clearAllText: t < 0.5 ? clearAllText : other.clearAllText,
      selectAllText: t < 0.5 ? selectAllText : other.selectAllText,
      invalidPhoneLengthMessage: t < 0.5
          ? invalidPhoneLengthMessage
          : other.invalidPhoneLengthMessage,
      postalCodeRequiredMessage: t < 0.5
          ? postalCodeRequiredMessage
          : other.postalCodeRequiredMessage,
      invalidPostalCodeMessage: t < 0.5
          ? invalidPostalCodeMessage
          : other.invalidPostalCodeMessage,
      filterMatcher: t < 0.5 ? filterMatcher : other.filterMatcher,
      comparator: t < 0.5 ? comparator : other.comparator,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CountryWidgetTheme &&
        _countryIterablesEqual(favoriteCountries, other.favoriteCountries) &&
        _countryIterablesEqual(excludedCountries, other.excludedCountries) &&
        pickerMode == other.pickerMode &&
        flagDisplayMode == other.flagDisplayMode &&
        flagShape == other.flagShape &&
        flagSize == other.flagSize &&
        flagBackgroundColor == other.flagBackgroundColor &&
        flagBorder == other.flagBorder &&
        flagBorderRadius == other.flagBorderRadius &&
        forceAlpha2Badge == other.forceAlpha2Badge &&
        useAlpha2BadgeOnWindows == other.useAlpha2BadgeOnWindows &&
        flagBuilder == other.flagBuilder &&
        searchHintText == other.searchHintText &&
        searchDecoration == other.searchDecoration &&
        searchFieldBuilder == other.searchFieldBuilder &&
        searchPadding == other.searchPadding &&
        searchTextStyle == other.searchTextStyle &&
        emptyResultsText == other.emptyResultsText &&
        emptyBuilder == other.emptyBuilder &&
        favoriteSectionTitle == other.favoriteSectionTitle &&
        allSectionTitle == other.allSectionTitle &&
        sectionHeaderStyle == other.sectionHeaderStyle &&
        sectionHeaderBuilder == other.sectionHeaderBuilder &&
        pickerTitleStyle == other.pickerTitleStyle &&
        itemTitleStyle == other.itemTitleStyle &&
        itemSubtitleStyle == other.itemSubtitleStyle &&
        itemTrailingStyle == other.itemTrailingStyle &&
        selectedTileColor == other.selectedTileColor &&
        tileColor == other.tileColor &&
        selectedIcon == other.selectedIcon &&
        itemContentPadding == other.itemContentPadding &&
        pickerBackgroundColor == other.pickerBackgroundColor &&
        pickerShape == other.pickerShape &&
        showDragHandle == other.showDragHandle &&
        confirmButtonText == other.confirmButtonText &&
        confirmButtonStyle == other.confirmButtonStyle &&
        clearAllText == other.clearAllText &&
        selectAllText == other.selectAllText &&
        invalidPhoneLengthMessage == other.invalidPhoneLengthMessage &&
        postalCodeRequiredMessage == other.postalCodeRequiredMessage &&
        invalidPostalCodeMessage == other.invalidPostalCodeMessage &&
        filterMatcher == other.filterMatcher &&
        comparator == other.comparator;
  }

  @override
  int get hashCode => Object.hashAll([
        _hashCountryIterable(favoriteCountries),
        _hashCountryIterable(excludedCountries),
        pickerMode,
        flagDisplayMode,
        flagShape,
        flagSize,
        flagBackgroundColor,
        flagBorder,
        flagBorderRadius,
        forceAlpha2Badge,
        useAlpha2BadgeOnWindows,
        flagBuilder,
        searchHintText,
        searchDecoration,
        searchFieldBuilder,
        searchPadding,
        searchTextStyle,
        emptyResultsText,
        emptyBuilder,
        favoriteSectionTitle,
        allSectionTitle,
        sectionHeaderStyle,
        sectionHeaderBuilder,
        pickerTitleStyle,
        itemTitleStyle,
        itemSubtitleStyle,
        itemTrailingStyle,
        selectedTileColor,
        tileColor,
        selectedIcon,
        itemContentPadding,
        pickerBackgroundColor,
        pickerShape,
        showDragHandle,
        confirmButtonText,
        confirmButtonStyle,
        clearAllText,
        selectAllText,
        invalidPhoneLengthMessage,
        postalCodeRequiredMessage,
        invalidPostalCodeMessage,
        filterMatcher,
        comparator,
      ]);
}

bool _countryIterablesEqual(Iterable<Country>? a, Iterable<Country>? b) {
  if (identical(a, b)) return true;
  if (a == null || b == null) return false;
  final iterA = a.iterator;
  final iterB = b.iterator;
  while (true) {
    final hasA = iterA.moveNext();
    final hasB = iterB.moveNext();
    if (hasA != hasB) return false;
    if (!hasA) return true;
    if (iterA.current.alpha2 != iterB.current.alpha2) return false;
  }
}

int _hashCountryIterable(Iterable<Country>? countries) {
  if (countries == null) return 0;
  return Object.hashAll([for (final c in countries) c.alpha2]);
}

double? _lerpDouble(double? a, double? b, double t) {
  if (a == b) return a;
  if (a == null || b == null) return t < 0.5 ? a : b;
  return a + (b - a) * t;
}
