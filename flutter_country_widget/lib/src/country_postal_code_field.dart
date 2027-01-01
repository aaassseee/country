import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

/// A postal/ZIP code [TextFormField] bound to a [Country] that automatically
/// validates input against [Country.postalCodeFormat] and adapts when a country
/// does not use postal codes.
class CountryPostalCodeField extends StatelessWidget {
  /// Creates a [CountryPostalCodeField] for [country].
  const CountryPostalCodeField({
    super.key,
    required this.country,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.onSaved,
    this.validator,
    this.autovalidateMode,
    this.enabled = true,
    this.validateFormat = true,
    this.hideWhenNotRequired = false,
    this.autoUppercase = true,
    this.requiredMessage = 'Postal code is required',
    this.invalidFormatMessage = 'Invalid postal code',
    this.decoration = const InputDecoration(
      labelText: 'Postal code',
    ),
    this.focusNode,
    this.textInputAction,
    this.onFieldSubmitted,
    this.style,
    this.autofillHints = const [AutofillHints.postalCode],
  });

  /// Country whose postal code rules govern this field.
  final Country country;

  /// Optional [TextEditingController].
  final TextEditingController? controller;

  /// Initial postal code text (ignored when [controller] is provided).
  final String? initialValue;

  /// Called when the postal code text changes.
  final ValueChanged<String>? onChanged;

  /// Called when the enclosing [Form] is saved.
  final FormFieldSetter<String>? onSaved;

  /// Optional custom validator executed after built-in validation passes.
  final FormFieldValidator<String>? validator;

  /// Controls automatic validation of the underlying [TextFormField].
  final AutovalidateMode? autovalidateMode;

  /// Whether the text field is enabled.
  final bool enabled;

  /// When `true` (default), validates non-empty input against
  /// [CountryExtension.isValidPostalCode] for countries where
  /// [Country.postalCode] is `true`.
  final bool validateFormat;

  /// When `true` and [Country.postalCode] is `false`, renders
  /// [SizedBox.shrink] instead of an input field.
  final bool hideWhenNotRequired;

  /// When `true` (default), automatically uppercases entered letters (helpful
  /// for alphanumeric postal codes such as UK and Canada).
  final bool autoUppercase;

  /// Error message shown when [Country.postalCode] is `true` and the input is
  /// empty.
  final String requiredMessage;

  /// Error message shown when the input fails [Country.postalCodeFormat].
  final String invalidFormatMessage;

  /// Decoration applied to the [TextFormField].
  final InputDecoration decoration;

  /// Optional [FocusNode].
  final FocusNode? focusNode;

  /// Action button shown on the software keyboard.
  final TextInputAction? textInputAction;

  /// Called when the user submits the field.
  final ValueChanged<String>? onFieldSubmitted;

  /// Optional text style.
  final TextStyle? style;

  /// Autofill hints for the postal code input.
  final Iterable<String>? autofillHints;

  String? _validate(String? value) {
    final trimmed = value?.trim() ?? '';
    if (validateFormat && country.postalCode) {
      if (trimmed.isEmpty) {
        return requiredMessage;
      }
      if (!country.isValidPostalCode(trimmed)) {
        return invalidFormatMessage;
      }
    }
    return validator?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    if (hideWhenNotRequired && !country.postalCode) {
      return const SizedBox.shrink();
    }

    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      focusNode: focusNode,
      enabled: enabled,
      autovalidateMode: autovalidateMode,
      textInputAction: textInputAction,
      textCapitalization: autoUppercase
          ? TextCapitalization.characters
          : TextCapitalization.none,
      inputFormatters: autoUppercase ? [_UpperCaseTextFormatter()] : null,
      style: style,
      autofillHints: autofillHints,
      decoration: decoration.copyWith(
        helperText: decoration.helperText ??
            (!country.postalCode ? 'Optional for ${country.alpha2}' : null),
      ),
      onChanged: onChanged,
      onSaved: onSaved,
      onFieldSubmitted: onFieldSubmitted,
      validator: _validate,
    );
  }
}

class _UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final upper = newValue.text.toUpperCase();
    if (upper == newValue.text) {
      return newValue;
    }
    return newValue.copyWith(text: upper);
  }
}
