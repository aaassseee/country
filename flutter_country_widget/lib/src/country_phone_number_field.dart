import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_flag.dart';
import 'country_picker.dart';
import 'country_picker_form_field.dart';
import 'country_widget_theme.dart';

/// Value object representing an international phone number composed of a
/// [country] and a [nationalNumber].
@immutable
class CountryPhoneNumber {
  /// Creates a [CountryPhoneNumber].
  const CountryPhoneNumber({
    required this.country,
    required this.nationalNumber,
  });

  /// Selected country providing the international calling code.
  final Country country;

  /// Raw national phone number text entered by the user.
  final String nationalNumber;

  /// Formatted E.164 international phone string (e.g. `'+85291234567'`), or
  /// `null` when [nationalNumber] contains no digits.
  String? get e164 => country.formatE164(nationalNumber);

  /// Whether [nationalNumber] matches [country]'s valid national number
  /// lengths.
  bool get isValidLength => country.isValidNationalNumberLength(nationalNumber);

  /// Whether [nationalNumber] is blank.
  bool get isEmpty => nationalNumber.trim().isEmpty;

  /// Returns a copy with updated fields.
  CountryPhoneNumber copyWith({
    Country? country,
    String? nationalNumber,
  }) {
    return CountryPhoneNumber(
      country: country ?? this.country,
      nationalNumber: nationalNumber ?? this.nationalNumber,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CountryPhoneNumber &&
          runtimeType == other.runtimeType &&
          country.alpha2 == other.country.alpha2 &&
          nationalNumber == other.nationalNumber;

  @override
  int get hashCode => Object.hash(country.alpha2, nationalNumber);

  @override
  String toString() =>
      'CountryPhoneNumber(country: ${country.alpha2}, nationalNumber: $nationalNumber, e164: $e164)';
}

/// An international phone number [TextFormField] with an interactive searchable
/// country dial-code selector, optional programmatic [countryController],
/// custom [prefixBuilder] / [pickerLauncher], E.164 auto-detection on paste,
/// optional national length validation, and [CountryWidgetTheme] support.
class CountryPhoneNumberField extends StatefulWidget {
  /// Creates a [CountryPhoneNumberField].
  const CountryPhoneNumberField({
    super.key,
    this.initialCountry,
    this.countryController,
    this.initialNumber,
    this.controller,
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
    this.pickerItemBuilder,
    this.filterMatcher,
    this.comparator,
    this.pickerBackgroundColor,
    this.pickerShape,
    this.onChanged,
    this.onCountryChanged,
    this.onSaved,
    this.validator,
    this.validateLength = false,
    this.invalidLengthMessage,
    this.autoDetectCountryFromPaste = true,
    this.showFlag = true,
    this.flagSize,
    this.flagShape,
    this.flagDisplayMode,
    this.flagBuilder,
    this.showDialCode = true,
    this.showDropdownIcon = true,
    this.dropdownIcon,
    this.showDivider = true,
    this.dividerColor,
    this.prefixPadding = const EdgeInsetsDirectional.fromSTEB(12, 8, 8, 8),
    this.dialCodeStyle,
    this.prefixBuilder,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.autovalidateMode,
    this.decoration = const InputDecoration(
      labelText: 'Phone number',
    ),
    this.focusNode,
    this.keyboardType = TextInputType.phone,
    this.textInputAction,
    this.textAlign = TextAlign.start,
    this.textAlignVertical,
    this.textDirection,
    this.maxLength,
    this.cursorColor,
    this.cursorWidth = 2.0,
    this.cursorHeight,
    this.cursorRadius,
    this.onTap,
    this.onEditingComplete,
    this.onFieldSubmitted,
    this.inputFormatters,
    this.style,
    this.autofillHints = const [AutofillHints.telephoneNumberNational],
    this.enableInteractiveSelection,
    this.scrollPadding = const EdgeInsets.all(20),
    this.buildCounter,
    this.mouseCursor,
    this.locale,
  });

  /// Initial selected country. Defaults to [countryController]'s value, the
  /// current context's country, or [Countries.usa].
  final Country? initialCountry;

  /// Optional [ValueNotifier] for reading and programmatically updating the
  /// selected country from outside this widget.
  ///
  /// Programmatic updates to [countryController] update the displayed country
  /// (and re-run validation when applicable) without firing [onChanged] or
  /// [onCountryChanged], matching [TextEditingController] semantics.
  final ValueNotifier<Country>? countryController;

  /// Initial national phone number text (ignored when [controller] is provided).
  final String? initialNumber;

  /// Optional external controller for the phone number input.
  final TextEditingController? controller;

  /// Pool of selectable countries.
  final Iterable<Country> selectableCountries;

  /// Countries pinned at the top of the country picker.
  final Iterable<Country>? favoriteCountries;

  /// Countries excluded from selection.
  final Iterable<Country>? excludedCountries;

  /// Presentation mode for the country picker.
  final CountryPickerMode? pickerMode;

  /// Custom picker launcher replacing the built-in bottom sheet / dialog.
  final CountryPickerLauncher? pickerLauncher;

  /// Optional title for the country picker sheet/dialog.
  final String? pickerTitle;

  /// Optional custom title widget for the country picker sheet/dialog.
  final Widget? pickerTitleWidget;

  /// Whether to show the search bar inside the picker.
  final bool showSearch;

  /// Whether to autofocus the search bar inside the picker.
  final bool autofocusSearch;

  /// Placeholder text inside the country picker search input.
  final String? searchHintText;

  /// Custom decoration for the picker search input.
  final InputDecoration? searchDecoration;

  /// Custom search field builder for the picker.
  final CountrySearchFieldBuilder? searchFieldBuilder;

  /// Custom row builder for the picker.
  final CountryPickerItemBuilder? pickerItemBuilder;

  /// Custom filter matcher for the picker.
  final CountryFilterMatcher? filterMatcher;

  /// Custom comparator for sorting countries in the picker.
  final Comparator<Country>? comparator;

  /// Background color for the picker sheet/dialog.
  final Color? pickerBackgroundColor;

  /// Shape for the picker sheet/dialog.
  final ShapeBorder? pickerShape;

  /// Called whenever the country or phone number changes.
  final ValueChanged<CountryPhoneNumber>? onChanged;

  /// Called whenever the selected country changes.
  final ValueChanged<Country>? onCountryChanged;

  /// Called when the enclosing [Form] is saved.
  final FormFieldSetter<CountryPhoneNumber>? onSaved;

  /// Optional custom validator receiving the full [CountryPhoneNumber].
  final FormFieldValidator<CountryPhoneNumber>? validator;

  /// When `true`, validates the phone number length against
  /// [Country.nationalNumberLengths] whenever the input is non-empty.
  final bool validateLength;

  /// Error message shown when [validateLength] fails.
  final String? invalidLengthMessage;

  /// When `true`, pasting or entering a `+`-prefixed international number
  /// automatically detects the country and strips the dial code prefix.
  final bool autoDetectCountryFromPaste;

  /// Whether to show [CountryFlag] next to the dial code prefix button.
  final bool showFlag;

  /// Flag size inside the default prefix button. Falls back to
  /// [CountryWidgetTheme.flagSize] or `20`.
  final double? flagSize;

  /// Flag shape inside the default prefix button.
  final CountryFlagShape? flagShape;

  /// Flag display mode override.
  final CountryFlagDisplayMode? flagDisplayMode;

  /// Custom flag widget builder.
  final CountryFlagBuilder? flagBuilder;

  /// Whether to show the dial code (e.g. `+1`) inside the default prefix button.
  final bool showDialCode;

  /// Whether to show the dropdown chevron inside the default prefix button.
  final bool showDropdownIcon;

  /// Custom dropdown icon inside the default prefix button.
  final Widget? dropdownIcon;

  /// Whether to show the vertical divider separating the prefix from the input.
  final bool showDivider;

  /// Color of the vertical divider inside the default prefix button.
  final Color? dividerColor;

  /// Padding around the default prefix button.
  final EdgeInsetsGeometry prefixPadding;

  /// Text style for the dial code inside the default prefix button.
  final TextStyle? dialCodeStyle;

  /// Completely replaces the default interactive prefix button.
  final CountryPhonePrefixBuilder? prefixBuilder;

  /// Whether the field and country selector are enabled.
  final bool enabled;

  /// Whether the text input is read-only.
  final bool readOnly;

  /// Whether the text input should autofocus.
  final bool autofocus;

  /// Controls automatic validation of the underlying [TextFormField].
  final AutovalidateMode? autovalidateMode;

  /// Decoration applied to the [TextFormField].
  ///
  /// Note: [InputDecoration.prefixIcon] is replaced by the country dial-code
  /// prefix button (or [prefixBuilder]).
  final InputDecoration decoration;

  /// Optional [FocusNode] for the text input.
  final FocusNode? focusNode;

  /// Keyboard type for the text input. Defaults to [TextInputType.phone].
  final TextInputType keyboardType;

  /// Action button shown on the software keyboard.
  final TextInputAction? textInputAction;

  /// Horizontal text alignment inside the phone input.
  final TextAlign textAlign;

  /// Vertical text alignment inside the phone input.
  final TextAlignVertical? textAlignVertical;

  /// Text direction for the phone input.
  final TextDirection? textDirection;

  /// Optional maximum character length for the phone input.
  final int? maxLength;

  /// Cursor color for the phone input.
  final Color? cursorColor;

  /// Cursor width for the phone input.
  final double cursorWidth;

  /// Cursor height for the phone input.
  final double? cursorHeight;

  /// Cursor radius for the phone input.
  final Radius? cursorRadius;

  /// Called when the phone text input is tapped.
  final GestureTapCallback? onTap;

  /// Called when editing is completed.
  final VoidCallback? onEditingComplete;

  /// Called when the user submits the field.
  final ValueChanged<CountryPhoneNumber>? onFieldSubmitted;

  /// Custom [TextInputFormatter]s. Defaults to allowing digits, `+`, spaces,
  /// hyphens, and parentheses.
  final List<TextInputFormatter>? inputFormatters;

  /// Text style for the phone number input.
  final TextStyle? style;

  /// Autofill hints for the phone number input.
  final Iterable<String>? autofillHints;

  /// Whether interactive text selection is enabled.
  final bool? enableInteractiveSelection;

  /// Padding used when scrolling the input into view.
  final EdgeInsets scrollPadding;

  /// Optional custom character counter builder.
  final InputCounterWidgetBuilder? buildCounter;

  /// Mouse cursor for the phone input.
  final MouseCursor? mouseCursor;

  /// Optional [Locale] override.
  final Locale? locale;

  @override
  State<CountryPhoneNumberField> createState() =>
      _CountryPhoneNumberFieldState();
}

class _CountryPhoneNumberFieldState extends State<CountryPhoneNumberField> {
  static final List<TextInputFormatter> _defaultFormattersWithPlus = [
    FilteringTextInputFormatter.allow(RegExp(r'[\d+\-\s()]')),
  ];
  static final List<TextInputFormatter> _defaultFormattersNoPlus = [
    FilteringTextInputFormatter.allow(RegExp(r'[\d\-\s()]')),
  ];

  final GlobalKey<FormFieldState<String>> _textFieldKey =
      GlobalKey<FormFieldState<String>>();
  TextEditingController? _internalController;
  Country? _country;
  Country? _initialResolvedCountry;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  Country get _effectiveCountry => _country ?? Countries.usa;

  List<Country> _allowedCountries(BuildContext context) {
    final countryTheme = CountryWidgetTheme.maybeOf(context);
    final excluded =
        widget.excludedCountries ?? countryTheme?.excludedCountries ?? const [];
    return widget.selectableCountries.exclude(excluded);
  }

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = TextEditingController(text: widget.initialNumber);
    }
    _country = widget.countryController?.value ?? widget.initialCountry;
    _initialResolvedCountry = _country;
    widget.countryController?.addListener(_handleCountryControllerChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_country == null) {
      final allowed = _allowedCountries(context);
      final candidate = widget.locale?.toCountry ?? context.currentCountry;
      if (candidate != null &&
          allowed.any((c) => c.alpha2 == candidate.alpha2)) {
        _country = candidate;
      } else if (allowed.any((c) => c.alpha2 == Countries.usa.alpha2)) {
        _country = Countries.usa;
      } else if (allowed.isNotEmpty) {
        _country = allowed.first;
      } else {
        _country = Countries.usa;
      }
      _initialResolvedCountry ??= _country;
    }
  }

  @override
  void didUpdateWidget(covariant CountryPhoneNumberField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.countryController != oldWidget.countryController) {
      oldWidget.countryController
          ?.removeListener(_handleCountryControllerChanged);
      widget.countryController?.addListener(_handleCountryControllerChanged);
      if (widget.countryController != null) {
        final next = widget.countryController!.value;
        final countryChanged = next.alpha2 != _country?.alpha2;
        _country = next;
        if (countryChanged) {
          _revalidateForCountryChange();
        }
      }
    }
    if (widget.controller != oldWidget.controller) {
      if (oldWidget.controller == null) {
        _internalController?.dispose();
        _internalController = null;
      }
      if (widget.controller == null) {
        _internalController = oldWidget.controller != null
            ? TextEditingController.fromValue(oldWidget.controller!.value)
            : TextEditingController(text: widget.initialNumber);
      }
    }
  }

  @override
  void dispose() {
    widget.countryController?.removeListener(_handleCountryControllerChanged);
    _internalController?.dispose();
    super.dispose();
  }

  void _revalidateForCountryChange() {
    final fieldState = _textFieldKey.currentState;
    if (fieldState == null) return;
    final shouldRevalidate = fieldState.hasError ||
        widget.autovalidateMode == AutovalidateMode.always ||
        (widget.autovalidateMode == AutovalidateMode.onUserInteraction &&
            _effectiveController.text.isNotEmpty);
    if (shouldRevalidate) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _textFieldKey.currentState?.validate();
      });
    }
  }

  void _handleCountryControllerChanged() {
    final next = widget.countryController?.value;
    if (next != null && next.alpha2 != _country?.alpha2) {
      setState(() => _country = next);
      _revalidateForCountryChange();
    }
  }

  void _handleFormReset() {
    final target = _initialResolvedCountry ?? Countries.usa;
    if (_country?.alpha2 != target.alpha2) {
      setState(() => _country = target);
      if (widget.countryController != null &&
          widget.countryController!.value.alpha2 != target.alpha2) {
        widget.countryController!.value = target;
      }
    }
  }

  void _setCountry(Country next) {
    if (next.alpha2 == _country?.alpha2) return;
    setState(() => _country = next);
    if (widget.countryController != null &&
        widget.countryController!.value.alpha2 != next.alpha2) {
      widget.countryController!.value = next;
    }
    widget.onCountryChanged?.call(next);
    _revalidateForCountryChange();
  }

  CountryPhoneNumber _currentValue([String? overrideText]) {
    return CountryPhoneNumber(
      country: _effectiveCountry,
      nationalNumber: overrideText ?? _effectiveController.text,
    );
  }

  Future<void> _pickCountry() async {
    if (!widget.enabled || widget.readOnly) return;
    final countryTheme = CountryWidgetTheme.maybeOf(context);
    final effectiveLocale = widget.locale ?? context.currentLocale;
    final effectiveMode = widget.pickerMode ??
        countryTheme?.pickerMode ??
        CountryPickerMode.bottomSheet;

    final Country? picked;
    if (widget.pickerLauncher != null) {
      picked = await widget.pickerLauncher!(context, _country);
    } else if (effectiveMode == CountryPickerMode.bottomSheet) {
      picked = await showCountryPickerBottomSheet(
        context: context,
        selectableCountries: widget.selectableCountries,
        favoriteCountries: widget.favoriteCountries,
        excludedCountries: widget.excludedCountries,
        selectedCountry: _country,
        title: widget.pickerTitle,
        titleWidget: widget.pickerTitleWidget,
        showSearch: widget.showSearch,
        autofocusSearch: widget.autofocusSearch,
        searchHintText: widget.searchHintText,
        searchDecoration: widget.searchDecoration,
        searchFieldBuilder: widget.searchFieldBuilder,
        itemBuilder: widget.pickerItemBuilder,
        filterMatcher: widget.filterMatcher,
        comparator: widget.comparator,
        backgroundColor: widget.pickerBackgroundColor,
        shape: widget.pickerShape,
        showFlag: widget.showFlag,
        flagSize: widget.flagSize,
        flagShape: widget.flagShape,
        flagDisplayMode: widget.flagDisplayMode,
        flagBuilder: widget.flagBuilder,
        showCallingCode: true,
        locale: effectiveLocale,
      );
    } else {
      picked = await showCountryPickerDialog(
        context: context,
        selectableCountries: widget.selectableCountries,
        favoriteCountries: widget.favoriteCountries,
        excludedCountries: widget.excludedCountries,
        selectedCountry: _country,
        title: widget.pickerTitle ?? 'Select country',
        titleWidget: widget.pickerTitleWidget,
        showSearch: widget.showSearch,
        autofocusSearch: widget.autofocusSearch,
        searchHintText: widget.searchHintText,
        searchDecoration: widget.searchDecoration,
        searchFieldBuilder: widget.searchFieldBuilder,
        itemBuilder: widget.pickerItemBuilder,
        filterMatcher: widget.filterMatcher,
        comparator: widget.comparator,
        backgroundColor: widget.pickerBackgroundColor,
        shape: widget.pickerShape,
        showFlag: widget.showFlag,
        flagSize: widget.flagSize,
        flagShape: widget.flagShape,
        flagDisplayMode: widget.flagDisplayMode,
        flagBuilder: widget.flagBuilder,
        showCallingCode: true,
        locale: effectiveLocale,
      );
    }

    if (!mounted) return;
    if (picked != null && picked.alpha2 != _country?.alpha2) {
      _setCountry(picked);
      widget.onChanged?.call(_currentValue());
    }
  }

  void _handleTextChanged(String rawText) {
    var text = rawText;
    final trimmed = text.trimLeft();
    if (widget.autoDetectCountryFromPaste &&
        (trimmed.startsWith('+') || trimmed.startsWith('(+'))) {
      final digits = trimmed.replaceAll(RegExp(r'\D'), '');
      // Wait for at least 4 digits on +1 numbers so NANP area-code
      // disambiguation (e.g. +1 242 Bahamas) can run without hijacking typing.
      final readyToDetect = !digits.startsWith('1') || digits.length >= 4;
      if (readyToDetect) {
        final detected = CountryUtils.fromPhoneNumber(trimmed);
        final allowed = _allowedCountries(context);
        if (detected != null &&
            digits.length > detected.countryCode.length &&
            allowed.any((c) => c.alpha2 == detected.alpha2)) {
          final codePattern = detected.countryCode.split('').join(r'[\s\-]*');
          final prefixRegex = RegExp(
            '^(?:\\(\\s*\\+\\s*$codePattern\\s*\\)|\\+\\s*(?:\\(\\s*$codePattern\\s*\\)|$codePattern))[\\s\\-]*',
          );
          final match = prefixRegex.firstMatch(trimmed);
          if (match != null) {
            final remainder = trimmed.substring(match.end);
            text = remainder;
            final countryChanged = detected.alpha2 != _country?.alpha2;
            if (countryChanged) {
              setState(() => _country = detected);
            }
            _effectiveController.value = TextEditingValue(
              text: remainder,
              selection: TextSelection.collapsed(offset: remainder.length),
            );
            if (countryChanged) {
              if (widget.countryController != null &&
                  widget.countryController!.value.alpha2 != detected.alpha2) {
                widget.countryController!.value = detected;
              }
              widget.onCountryChanged?.call(detected);
              _revalidateForCountryChange();
            }
          }
        }
      }
    }

    widget.onChanged?.call(_currentValue(text));
  }

  String? _validate(String? text) {
    final value = _currentValue(text ?? '');
    if (widget.validateLength && !value.isEmpty && !value.isValidLength) {
      final countryTheme = CountryWidgetTheme.maybeOf(context);
      return widget.invalidLengthMessage ??
          countryTheme?.invalidPhoneLengthMessage ??
          'Invalid phone number length';
    }
    return widget.validator?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final country = _effectiveCountry;
    final theme = Theme.of(context);
    final countryTheme = CountryWidgetTheme.maybeOf(context);
    final effectiveLocale = widget.locale ?? context.currentLocale;
    final canPick = widget.enabled && !widget.readOnly;
    final effectiveDialStyle = (widget.dialCodeStyle ??
            widget.style ??
            theme.textTheme.bodyLarge)
        ?.copyWith(
      color: widget.enabled ? null : theme.disabledColor,
    );

    final Widget prefixButton = widget.prefixBuilder != null
        ? widget.prefixBuilder!(context, country, canPick ? _pickCountry : null)
        : Semantics(
            button: true,
            enabled: canPick,
            label:
                '${country.isoLocalizedShortNameOrDefault(effectiveLocale)} ${country.dialCode}',
            excludeSemantics: true,
            child: InkWell(
              onTap: canPick ? _pickCountry : null,
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: widget.prefixPadding,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.showFlag) ...[
                      CountryFlag(
                        country: country,
                        size: widget.flagSize ?? countryTheme?.flagSize ?? 20,
                        shape: widget.flagShape,
                        displayMode: widget.flagDisplayMode,
                        includeSemantics: false,
                        locale: effectiveLocale,
                        builder: widget.flagBuilder,
                      ),
                      if (widget.showDialCode) const SizedBox(width: 6),
                    ],
                    if (widget.showDialCode)
                      Text(
                        country.dialCode,
                        textDirection: TextDirection.ltr,
                        style: effectiveDialStyle,
                      ),
                    if (widget.showDropdownIcon) ...[
                      const SizedBox(width: 2),
                      widget.dropdownIcon ??
                          Icon(
                            Icons.arrow_drop_down,
                            size: 20,
                            color: canPick
                                ? theme.colorScheme.onSurfaceVariant
                                : theme.disabledColor,
                          ),
                    ],
                    if (widget.showDivider) ...[
                      const SizedBox(width: 6),
                      Container(
                        width: 1,
                        height: 20,
                        color: widget.dividerColor ??
                            theme.colorScheme.outlineVariant,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );

    return _CountryResetHook(
      onCountryReset: _handleFormReset,
      child: TextFormField(
        key: _textFieldKey,
        controller: _effectiveController,
        focusNode: widget.focusNode,
        enabled: widget.enabled,
        readOnly: widget.readOnly,
        autofocus: widget.autofocus,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        textAlign: widget.textAlign,
        textAlignVertical: widget.textAlignVertical,
        textDirection: widget.textDirection,
        maxLength: widget.maxLength,
        cursorColor: widget.cursorColor,
        cursorWidth: widget.cursorWidth,
        cursorHeight: widget.cursorHeight,
        cursorRadius: widget.cursorRadius,
        autovalidateMode: widget.autovalidateMode,
        style: widget.style,
        autofillHints: widget.autofillHints,
        enableInteractiveSelection: widget.enableInteractiveSelection,
        scrollPadding: widget.scrollPadding,
        buildCounter: widget.buildCounter,
        mouseCursor: widget.mouseCursor,
        inputFormatters: widget.inputFormatters ??
            (widget.autoDetectCountryFromPaste
                ? _defaultFormattersWithPlus
                : _defaultFormattersNoPlus),
        decoration: widget.decoration.copyWith(
          prefixIcon: prefixButton,
        ),
        onTap: widget.onTap,
        onEditingComplete: widget.onEditingComplete,
        onChanged: _handleTextChanged,
        onSaved: (text) => widget.onSaved?.call(_currentValue(text ?? '')),
        onFieldSubmitted: (text) =>
            widget.onFieldSubmitted?.call(_currentValue(text)),
        validator: _validate,
      ),
    );
  }
}

class _CountryResetHook extends FormField<void> {
  _CountryResetHook({
    required this.onCountryReset,
    required Widget child,
  }) : super(builder: (_) => child);

  final VoidCallback onCountryReset;

  @override
  FormFieldState<void> createState() => _CountryResetHookState();
}

class _CountryResetHookState extends FormFieldState<void> {
  @override
  void reset() {
    super.reset();
    (widget as _CountryResetHook).onCountryReset();
  }
}
