import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_flag.dart';
import 'country_picker.dart';
import 'country_picker_form_field.dart';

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
/// country dial-code selector, optional E.164 auto-detection on paste, and
/// optional national length validation.
class CountryPhoneNumberField extends StatefulWidget {
  /// Creates a [CountryPhoneNumberField].
  const CountryPhoneNumberField({
    super.key,
    this.initialCountry,
    this.initialNumber,
    this.controller,
    this.selectableCountries = Countries.values,
    this.favoriteCountries = const [],
    this.excludedCountries = const [],
    this.pickerMode = CountryPickerMode.bottomSheet,
    this.pickerTitle,
    this.searchHintText = 'Search country, code, or dial code',
    this.onChanged,
    this.onCountryChanged,
    this.onSaved,
    this.validator,
    this.validateLength = false,
    this.invalidLengthMessage = 'Invalid phone number length',
    this.autoDetectCountryFromPaste = true,
    this.showFlag = true,
    this.enabled = true,
    this.autovalidateMode,
    this.decoration = const InputDecoration(
      labelText: 'Phone number',
    ),
    this.focusNode,
    this.textInputAction,
    this.onFieldSubmitted,
    this.inputFormatters,
    this.style,
    this.autofillHints = const [AutofillHints.telephoneNumberNational],
    this.locale,
  });

  /// Initial selected country. Defaults to the current context's country or
  /// [Countries.usa] if unavailable.
  final Country? initialCountry;

  /// Initial national phone number text (ignored when [controller] is provided).
  final String? initialNumber;

  /// Optional external controller for the phone number input.
  final TextEditingController? controller;

  /// Pool of selectable countries.
  final Iterable<Country> selectableCountries;

  /// Countries pinned at the top of the country picker.
  final Iterable<Country> favoriteCountries;

  /// Countries excluded from selection.
  final Iterable<Country> excludedCountries;

  /// Presentation mode for the country picker.
  final CountryPickerMode pickerMode;

  /// Optional title for the country picker sheet/dialog.
  final String? pickerTitle;

  /// Placeholder text inside the country picker search input.
  final String searchHintText;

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
  final String invalidLengthMessage;

  /// When `true`, pasting or entering a `+`-prefixed international number
  /// automatically detects the country and strips the dial code prefix.
  final bool autoDetectCountryFromPaste;

  /// Whether to show [CountryFlag] next to the dial code prefix button.
  final bool showFlag;

  /// Whether the field and country selector are enabled.
  final bool enabled;

  /// Controls automatic validation of the underlying [TextFormField].
  final AutovalidateMode? autovalidateMode;

  /// Decoration applied to the [TextFormField].
  final InputDecoration decoration;

  /// Optional [FocusNode] for the text input.
  final FocusNode? focusNode;

  /// Action button shown on the software keyboard.
  final TextInputAction? textInputAction;

  /// Called when the user submits the field.
  final ValueChanged<CountryPhoneNumber>? onFieldSubmitted;

  /// Custom [TextInputFormatter]s. Defaults to allowing digits, `+`, spaces,
  /// hyphens, and parentheses.
  final List<TextInputFormatter>? inputFormatters;

  /// Text style for the phone number input.
  final TextStyle? style;

  /// Autofill hints for the phone number input.
  final Iterable<String>? autofillHints;

  /// Optional [Locale] override.
  final Locale? locale;

  @override
  State<CountryPhoneNumberField> createState() =>
      _CountryPhoneNumberFieldState();
}

class _CountryPhoneNumberFieldState extends State<CountryPhoneNumberField> {
  TextEditingController? _internalController;
  Country? _country;

  TextEditingController get _effectiveController =>
      widget.controller ?? _internalController!;

  List<Country> get _allowedCountries =>
      widget.selectableCountries.exclude(widget.excludedCountries);

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _internalController = TextEditingController(text: widget.initialNumber);
    }
    _country = widget.initialCountry;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_country == null) {
      final allowed = _allowedCountries;
      final candidate = context.currentCountry;
      if (candidate != null && allowed.any((c) => c.alpha2 == candidate.alpha2)) {
        _country = candidate;
      } else if (allowed.any((c) => c.alpha2 == Countries.usa.alpha2)) {
        _country = Countries.usa;
      } else if (allowed.isNotEmpty) {
        _country = allowed.first;
      } else {
        _country = Countries.usa;
      }
    }
  }

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  CountryPhoneNumber _currentValue([String? overrideText]) {
    return CountryPhoneNumber(
      country: _country!,
      nationalNumber: overrideText ?? _effectiveController.text,
    );
  }

  Future<void> _pickCountry() async {
    if (!widget.enabled) return;
    final effectiveLocale = widget.locale ?? context.currentLocale;
    final Country? picked;
    if (widget.pickerMode == CountryPickerMode.bottomSheet) {
      picked = await showCountryPickerBottomSheet(
        context: context,
        selectableCountries: widget.selectableCountries,
        favoriteCountries: widget.favoriteCountries,
        excludedCountries: widget.excludedCountries,
        selectedCountry: _country,
        title: widget.pickerTitle,
        searchHintText: widget.searchHintText,
        showFlag: widget.showFlag,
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
        searchHintText: widget.searchHintText,
        showFlag: widget.showFlag,
        showCallingCode: true,
        locale: effectiveLocale,
      );
    }

    if (!mounted) return;
    if (picked != null && picked.alpha2 != _country?.alpha2) {
      setState(() => _country = picked);
      widget.onCountryChanged?.call(picked);
      widget.onChanged?.call(_currentValue());
    }
  }

  void _handleTextChanged(String rawText) {
    var text = rawText;
    if (widget.autoDetectCountryFromPaste && text.trimLeft().startsWith('+')) {
      final trimmed = text.trimLeft();
      final detected = CountryUtils.fromPhoneNumber(trimmed);
      if (detected != null &&
          trimmed.length > detected.dialCode.length &&
          _allowedCountries.any((c) => c.alpha2 == detected.alpha2)) {
        final remainder =
            trimmed.substring(detected.dialCode.length).trimLeft();
        if (detected.alpha2 != _country?.alpha2) {
          setState(() => _country = detected);
          widget.onCountryChanged?.call(detected);
        }
        text = remainder;
        _effectiveController.value = TextEditingValue(
          text: remainder,
          selection: TextSelection.collapsed(offset: remainder.length),
        );
      }
    }

    widget.onChanged?.call(_currentValue(text));
  }

  String? _validate(String? text) {
    final value = _currentValue(text ?? '');
    if (widget.validateLength &&
        !value.isEmpty &&
        !value.isValidLength) {
      return widget.invalidLengthMessage;
    }
    return widget.validator?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final country = _country ?? Countries.usa;
    final theme = Theme.of(context);

    final prefixButton = InkWell(
      onTap: widget.enabled ? _pickCountry : null,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 8, 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.showFlag) ...[
              CountryFlag(country: country, size: 20),
              const SizedBox(width: 6),
            ],
            Text(
              country.dialCode,
              style: widget.style ?? theme.textTheme.bodyLarge,
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.arrow_drop_down,
              size: 20,
              color: widget.enabled
                  ? theme.colorScheme.onSurfaceVariant
                  : theme.disabledColor,
            ),
            const SizedBox(width: 6),
            Container(
              width: 1,
              height: 20,
              color: theme.colorScheme.outlineVariant,
            ),
          ],
        ),
      ),
    );

    return TextFormField(
      controller: _effectiveController,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      keyboardType: TextInputType.phone,
      textInputAction: widget.textInputAction,
      autovalidateMode: widget.autovalidateMode,
      style: widget.style,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters ??
          [FilteringTextInputFormatter.allow(RegExp(r'[\d+\-\s()]'))],
      decoration: widget.decoration.copyWith(
        prefixIcon: prefixButton,
      ),
      onChanged: _handleTextChanged,
      onSaved: (text) => widget.onSaved?.call(_currentValue(text ?? '')),
      onFieldSubmitted: (text) =>
          widget.onFieldSubmitted?.call(_currentValue(text)),
      validator: _validate,
    );
  }
}
