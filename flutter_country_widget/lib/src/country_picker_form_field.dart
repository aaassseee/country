import 'package:flutter/material.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_flag.dart';
import 'country_picker.dart';
import 'country_widget_theme.dart';

/// Presentation style used when tapping a country picker trigger.
enum CountryPickerMode {
  /// Opens a modal bottom sheet ([showCountryPickerBottomSheet]).
  bottomSheet,

  /// Opens a dialog ([showCountryPickerDialog]).
  dialog,
}

/// A [FormField] that displays the selected [Country] inside an [InputDecorator]
/// and opens a searchable country picker bottom sheet, dialog, or custom
/// [pickerLauncher] when tapped.
class CountryPickerFormField extends FormField<Country> {
  /// Creates a [CountryPickerFormField].
  CountryPickerFormField({
    super.key,
    super.initialValue,
    super.onSaved,
    super.validator,
    super.autovalidateMode,
    super.enabled = true,
    super.restorationId,
    this.onChanged,
    this.selectableCountries = Countries.values,
    this.favoriteCountries,
    this.excludedCountries,
    this.pickerMode,
    this.pickerLauncher,
    this.pickerTitle,
    this.pickerTitleWidget,
    this.showSearch = true,
    this.autofocusSearch = false,
    this.searchHintText,
    this.searchDecoration,
    this.searchFieldBuilder,
    this.favoriteSectionTitle,
    this.allSectionTitle,
    this.showSectionHeaders = true,
    this.pickerItemBuilder,
    this.pickerTitleBuilder,
    this.pickerSubtitleBuilder,
    this.pickerEmptyBuilder,
    this.filterMatcher,
    this.comparator,
    this.pickerBackgroundColor,
    this.pickerShape,
    this.pickerInitialChildSize = 0.75,
    this.pickerMaxWidth = 480,
    this.pickerMaxHeight = 600,
    this.decoration = const InputDecoration(),
    this.hintText,
    this.hintStyle,
    this.selectedTextStyle,
    this.placeholderBuilder,
    this.showFlag = true,
    this.flagSize,
    this.flagShape,
    this.flagDisplayMode,
    this.flagBuilder,
    this.showCallingCode = false,
    this.showCurrencyCode = false,
    this.showAlpha2 = false,
    this.allowClear = false,
    this.sortByName = true,
    this.trailingIcon,
    this.clearIcon,
    this.clearTooltip = 'Clear selection',
    this.borderRadius,
    this.focusNode,
    this.autofocus = false,
    this.mouseCursor,
    this.selectedBuilder,
    this.locale,
  }) : super(
          builder: (field) =>
              (field as _CountryPickerFormFieldState)._buildField(field.context),
        );

  /// Called when the selected country changes.
  final ValueChanged<Country?>? onChanged;

  /// Pool of selectable countries.
  final Iterable<Country> selectableCountries;

  /// Countries pinned at the top of the picker.
  final Iterable<Country>? favoriteCountries;

  /// Countries excluded from selection.
  final Iterable<Country>? excludedCountries;

  /// Presentation mode for the picker ([CountryPickerMode.bottomSheet] or
  /// [CountryPickerMode.dialog]).
  final CountryPickerMode? pickerMode;

  /// Custom picker launcher replacing the built-in sheet/dialog.
  final CountryPickerLauncher? pickerLauncher;

  /// Optional title for the picker sheet/dialog.
  final String? pickerTitle;

  /// Optional custom title widget for the picker sheet/dialog.
  final Widget? pickerTitleWidget;

  /// Whether to show the search bar inside the picker.
  final bool showSearch;

  /// Whether to autofocus the search bar inside the picker.
  final bool autofocusSearch;

  /// Placeholder text inside the picker search input.
  final String? searchHintText;

  /// Custom decoration for the picker search input.
  final InputDecoration? searchDecoration;

  /// Custom search field builder for the picker.
  final CountrySearchFieldBuilder? searchFieldBuilder;

  /// Section header shown above favorite countries.
  final String? favoriteSectionTitle;

  /// Section header shown above remaining countries.
  final String? allSectionTitle;

  /// Whether to display section headers when favorites are present.
  final bool showSectionHeaders;

  /// Custom row builder for the picker.
  final CountryPickerItemBuilder? pickerItemBuilder;

  /// Custom title builder for default picker rows.
  final CountryWidgetBuilder? pickerTitleBuilder;

  /// Custom subtitle builder for default picker rows.
  final CountryWidgetBuilder? pickerSubtitleBuilder;

  /// Custom empty-state builder for the picker.
  final WidgetBuilder? pickerEmptyBuilder;

  /// Custom search filter predicate for the picker.
  final CountryFilterMatcher? filterMatcher;

  /// Custom comparator for sorting countries in the picker.
  final Comparator<Country>? comparator;

  /// Background color for the picker sheet/dialog.
  final Color? pickerBackgroundColor;

  /// Shape for the picker sheet/dialog.
  final ShapeBorder? pickerShape;

  /// Initial height ratio for bottom-sheet mode.
  final double pickerInitialChildSize;

  /// Maximum width for dialog mode.
  final double pickerMaxWidth;

  /// Maximum height for dialog mode.
  final double pickerMaxHeight;

  /// Decoration applied to the [InputDecorator].
  final InputDecoration decoration;

  /// Optional hint text when no country is selected.
  final String? hintText;

  /// Optional text style for [hintText].
  final TextStyle? hintStyle;

  /// Optional text style for the selected country label.
  final TextStyle? selectedTextStyle;

  /// Custom placeholder widget when no country is selected.
  final WidgetBuilder? placeholderBuilder;

  /// Whether to show [CountryFlag] next to the selected country.
  final bool showFlag;

  /// Size of the flag. Falls back to [CountryWidgetTheme.flagSize] or `20`.
  final double? flagSize;

  /// Shape override for the embedded [CountryFlag].
  final CountryFlagShape? flagShape;

  /// Display mode override for the embedded [CountryFlag].
  final CountryFlagDisplayMode? flagDisplayMode;

  /// Custom flag widget builder.
  final CountryFlagBuilder? flagBuilder;

  /// Whether to show the international calling code.
  final bool showCallingCode;

  /// Whether to show the ISO 4217 currency code.
  final bool showCurrencyCode;

  /// Whether to show the ISO 3166-1 alpha-2 code.
  final bool showAlpha2;

  /// Whether to display a clear button when a country is selected.
  final bool allowClear;

  /// Whether to sort countries alphabetically by localized short name.
  final bool sortByName;

  /// Custom trailing dropdown icon.
  final Widget? trailingIcon;

  /// Custom clear icon when [allowClear] is `true`.
  final Widget? clearIcon;

  /// Tooltip for the clear icon button.
  final String clearTooltip;

  /// Ink splash border radius.
  final BorderRadius? borderRadius;

  /// Optional [FocusNode] for keyboard focus management.
  final FocusNode? focusNode;

  /// Whether this field should autofocus.
  final bool autofocus;

  /// Optional mouse cursor.
  final MouseCursor? mouseCursor;

  /// Custom builder for the selected country display.
  final CountryWidgetBuilder? selectedBuilder;

  /// Optional [Locale] override.
  final Locale? locale;

  @override
  FormFieldState<Country> createState() => _CountryPickerFormFieldState();
}

class _CountryPickerFormFieldState extends FormFieldState<Country> {
  FocusNode? _internalFocusNode;

  FocusNode get _effectiveFocusNode => widget.focusNode ?? _internalFocusNode!;

  @override
  CountryPickerFormField get widget => super.widget as CountryPickerFormField;

  @override
  void initState() {
    super.initState();
    if (widget.focusNode == null) {
      _internalFocusNode = FocusNode();
    }
    _effectiveFocusNode.addListener(_handleFocusChanged);
  }

  @override
  void didUpdateWidget(covariant CountryPickerFormField oldWidget) {
    super.didUpdateWidget(oldWidget);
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

    if (widget.initialValue?.alpha2 != oldWidget.initialValue?.alpha2) {
      setValue(widget.initialValue);
      final shouldRevalidate = hasError ||
          widget.autovalidateMode == AutovalidateMode.always ||
          (widget.autovalidateMode == AutovalidateMode.onUserInteraction &&
              widget.initialValue != null);
      if (shouldRevalidate) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) validate();
        });
      }
    }
  }

  @override
  void dispose() {
    _effectiveFocusNode.removeListener(_handleFocusChanged);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _handleFocusChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openPicker() async {
    if (!widget.enabled) return;
    if (!_effectiveFocusNode.hasFocus) {
      _effectiveFocusNode.requestFocus();
    }

    final countryTheme = CountryWidgetTheme.maybeOf(context);
    final effectiveLocale = widget.locale ?? context.currentLocale;
    final effectiveMode = widget.pickerMode ??
        countryTheme?.pickerMode ??
        CountryPickerMode.bottomSheet;
    final selected = value;

    final Country? picked;
    if (widget.pickerLauncher != null) {
      picked = await widget.pickerLauncher!(context, selected);
    } else if (effectiveMode == CountryPickerMode.bottomSheet) {
      picked = await showCountryPickerBottomSheet(
        context: context,
        selectableCountries: widget.selectableCountries,
        favoriteCountries: widget.favoriteCountries,
        excludedCountries: widget.excludedCountries,
        selectedCountry: selected,
        title: widget.pickerTitle,
        titleWidget: widget.pickerTitleWidget,
        sortByName: widget.sortByName,
        comparator: widget.comparator,
        filterMatcher: widget.filterMatcher,
        showSearch: widget.showSearch,
        autofocusSearch: widget.autofocusSearch,
        searchHintText: widget.searchHintText,
        searchDecoration: widget.searchDecoration,
        searchFieldBuilder: widget.searchFieldBuilder,
        favoriteSectionTitle: widget.favoriteSectionTitle,
        allSectionTitle: widget.allSectionTitle,
        showSectionHeaders: widget.showSectionHeaders,
        showFlag: widget.showFlag,
        flagSize: widget.flagSize,
        flagShape: widget.flagShape,
        flagDisplayMode: widget.flagDisplayMode,
        flagBuilder: widget.flagBuilder,
        showCallingCode: widget.showCallingCode,
        showCurrencyCode: widget.showCurrencyCode,
        showAlpha2: widget.showAlpha2,
        itemBuilder: widget.pickerItemBuilder,
        titleBuilder: widget.pickerTitleBuilder,
        subtitleBuilder: widget.pickerSubtitleBuilder,
        emptyBuilder: widget.pickerEmptyBuilder,
        backgroundColor: widget.pickerBackgroundColor,
        shape: widget.pickerShape,
        initialChildSize: widget.pickerInitialChildSize,
        locale: effectiveLocale,
      );
    } else {
      picked = await showCountryPickerDialog(
        context: context,
        selectableCountries: widget.selectableCountries,
        favoriteCountries: widget.favoriteCountries,
        excludedCountries: widget.excludedCountries,
        selectedCountry: selected,
        title: widget.pickerTitle,
        titleWidget: widget.pickerTitleWidget,
        sortByName: widget.sortByName,
        comparator: widget.comparator,
        filterMatcher: widget.filterMatcher,
        showSearch: widget.showSearch,
        autofocusSearch: widget.autofocusSearch,
        searchHintText: widget.searchHintText,
        searchDecoration: widget.searchDecoration,
        searchFieldBuilder: widget.searchFieldBuilder,
        favoriteSectionTitle: widget.favoriteSectionTitle,
        allSectionTitle: widget.allSectionTitle,
        showSectionHeaders: widget.showSectionHeaders,
        showFlag: widget.showFlag,
        flagSize: widget.flagSize,
        flagShape: widget.flagShape,
        flagDisplayMode: widget.flagDisplayMode,
        flagBuilder: widget.flagBuilder,
        showCallingCode: widget.showCallingCode,
        showCurrencyCode: widget.showCurrencyCode,
        showAlpha2: widget.showAlpha2,
        itemBuilder: widget.pickerItemBuilder,
        titleBuilder: widget.pickerTitleBuilder,
        subtitleBuilder: widget.pickerSubtitleBuilder,
        emptyBuilder: widget.pickerEmptyBuilder,
        backgroundColor: widget.pickerBackgroundColor,
        shape: widget.pickerShape,
        maxWidth: widget.pickerMaxWidth,
        maxHeight: widget.pickerMaxHeight,
        locale: effectiveLocale,
      );
    }

    if (!mounted) return;
    if (picked != null) {
      didChange(picked);
      widget.onChanged?.call(picked);
    }
  }

  Widget _buildField(BuildContext context) {
    final theme = Theme.of(context);
    final countryTheme = CountryWidgetTheme.maybeOf(context);
    final effectiveLocale = widget.locale ?? context.currentLocale;
    final selected = value;
    final hasCustomPlaceholder =
        selected == null && widget.placeholderBuilder != null;
    final effectiveHintText =
        hasCustomPlaceholder ? null : (widget.hintText ?? widget.decoration.hintText);

    final effectiveDecoration = widget.decoration
        .applyDefaults(theme.inputDecorationTheme)
        .copyWith(
          errorText: errorText,
          enabled: widget.enabled,
          hintText: effectiveHintText,
          hintStyle: widget.hintStyle ?? widget.decoration.hintStyle,
          suffixIcon: widget.decoration.suffixIcon ??
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.allowClear && selected != null && widget.enabled)
                    IconButton(
                      icon: widget.clearIcon ??
                          const Icon(Icons.clear, size: 20),
                      tooltip: widget.clearTooltip,
                      onPressed: () {
                        didChange(null);
                        widget.onChanged?.call(null);
                      },
                    ),
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 12),
                    child:
                        widget.trailingIcon ?? const Icon(Icons.arrow_drop_down),
                  ),
                ],
              ),
        );

    Widget content;
    if (selected == null) {
      content = hasCustomPlaceholder
          ? widget.placeholderBuilder!(context)
          : IgnorePointer(
              child: Text(
                '',
                style: widget.selectedTextStyle ?? theme.textTheme.bodyLarge,
              ),
            );
    } else if (widget.selectedBuilder != null) {
      content = widget.selectedBuilder!(context, selected);
    } else {
      final suffixParts = <String>[
        if (widget.showAlpha2) selected.alpha2,
        if (widget.showCallingCode) selected.dialCode,
        if (widget.showCurrencyCode) selected.currencyCode,
      ];
      final text = suffixParts.isEmpty
          ? selected.isoLocalizedShortNameOrDefault(effectiveLocale)
          : '${selected.isoLocalizedShortNameOrDefault(effectiveLocale)} (${suffixParts.join(' · ')})';
      content = Row(
        children: [
          if (widget.showFlag) ...[
            CountryFlag(
              country: selected,
              size: widget.flagSize ?? countryTheme?.flagSize ?? 20,
              shape: widget.flagShape,
              displayMode: widget.flagDisplayMode,
              includeSemantics: false,
              locale: effectiveLocale,
              builder: widget.flagBuilder,
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              text,
              style: (widget.selectedTextStyle ?? theme.textTheme.bodyLarge)
                  ?.copyWith(
                color: widget.enabled ? null : theme.disabledColor,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    return Semantics(
      button: true,
      enabled: widget.enabled,
      child: InkWell(
        onTap: widget.enabled ? _openPicker : null,
        focusNode: _effectiveFocusNode,
        autofocus: widget.autofocus,
        mouseCursor: widget.mouseCursor,
        borderRadius: widget.borderRadius ?? BorderRadius.circular(4),
        child: InputDecorator(
          decoration: effectiveDecoration,
          isEmpty: selected == null && !hasCustomPlaceholder,
          isFocused: _effectiveFocusNode.hasFocus,
          child: content,
        ),
      ),
    );
  }
}
