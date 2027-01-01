import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_widget_theme.dart';

/// Builder returning optional helper text for a country without postal codes.
typedef CountryOptionalHelperTextBuilder = String? Function(
  BuildContext context,
  Country country,
);

/// A postal/ZIP code [TextFormField] bound to a [Country] that automatically
/// validates input against [Country.postalCodeFormat], adapts when a country
/// does not use postal codes, and inherits message defaults from
/// [CountryWidgetTheme].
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
    this.readOnly = false,
    this.autofocus = false,
    this.validateFormat = true,
    this.caseSensitiveValidation = false,
    this.hideWhenNotRequired = false,
    this.autoUppercase = true,
    this.showOptionalHelperText = true,
    this.optionalHelperTextBuilder,
    this.requiredMessage,
    this.invalidFormatMessage,
    this.decoration = const InputDecoration(
      labelText: 'Postal code',
    ),
    this.focusNode,
    this.keyboardType,
    this.textInputAction,
    this.textAlign = TextAlign.start,
    this.maxLength,
    this.cursorColor,
    this.onTap,
    this.onEditingComplete,
    this.onFieldSubmitted,
    this.inputFormatters,
    this.style,
    this.autofillHints = const [AutofillHints.postalCode],
    this.enableInteractiveSelection,
    this.scrollPadding = const EdgeInsets.all(20),
    this.buildCounter,
    this.mouseCursor,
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

  /// Whether the text field is read-only.
  final bool readOnly;

  /// Whether the text field should autofocus.
  final bool autofocus;

  /// When `true` (default), validates input against
  /// [CountryExtension.isValidPostalCode] for countries where
  /// [Country.postalCode] is `true`.
  final bool validateFormat;

  /// Whether postal code regex validation should be case-sensitive.
  final bool caseSensitiveValidation;

  /// When `true` and [Country.postalCode] is `false`, renders
  /// [SizedBox.shrink] instead of an input field.
  final bool hideWhenNotRequired;

  /// When `true` (default), automatically uppercases entered letters (helpful
  /// for alphanumeric postal codes such as UK and Canada).
  final bool autoUppercase;

  /// Whether to automatically display helper text when [Country.postalCode] is
  /// `false` and [decoration.helperText] is `null`.
  final bool showOptionalHelperText;

  /// Custom helper text generator for countries where [Country.postalCode] is
  /// `false`.
  final CountryOptionalHelperTextBuilder? optionalHelperTextBuilder;

  /// Error message shown when [Country.postalCode] is `true` and the input is
  /// empty. Falls back to [CountryWidgetTheme.postalCodeRequiredMessage].
  final String? requiredMessage;

  /// Error message shown when the input fails [Country.postalCodeFormat].
  /// Falls back to [CountryWidgetTheme.invalidPostalCodeMessage].
  final String? invalidFormatMessage;

  /// Decoration applied to the [TextFormField].
  final InputDecoration decoration;

  /// Optional [FocusNode].
  final FocusNode? focusNode;

  /// Optional keyboard type override (e.g. [TextInputType.number]).
  final TextInputType? keyboardType;

  /// Action button shown on the software keyboard.
  final TextInputAction? textInputAction;

  /// Horizontal text alignment inside the postal code input.
  final TextAlign textAlign;

  /// Optional maximum character length.
  final int? maxLength;

  /// Cursor color.
  final Color? cursorColor;

  /// Called when the field is tapped.
  final GestureTapCallback? onTap;

  /// Called when editing is completed.
  final VoidCallback? onEditingComplete;

  /// Called when the user submits the field.
  final ValueChanged<String>? onFieldSubmitted;

  /// Optional custom [TextInputFormatter]s applied after auto-uppercasing.
  final List<TextInputFormatter>? inputFormatters;

  /// Optional text style.
  final TextStyle? style;

  /// Autofill hints for the postal code input.
  final Iterable<String>? autofillHints;

  /// Whether interactive selection is enabled.
  final bool? enableInteractiveSelection;

  /// Padding used when scrolling the field into view.
  final EdgeInsets scrollPadding;

  /// Optional custom character counter builder.
  final InputCounterWidgetBuilder? buildCounter;

  /// Mouse cursor for the field.
  final MouseCursor? mouseCursor;

  String? _validate(BuildContext context, String? value) {
    final trimmed = value?.trim() ?? '';
    if (validateFormat && country.postalCode) {
      final countryTheme = CountryWidgetTheme.maybeOf(context);
      if (trimmed.isEmpty) {
        return requiredMessage ??
            countryTheme?.postalCodeRequiredMessage ??
            'Postal code is required';
      }
      if (!country.isValidPostalCode(
        trimmed,
        caseSensitive: caseSensitiveValidation,
      )) {
        return invalidFormatMessage ??
            countryTheme?.invalidPostalCodeMessage ??
            'Invalid postal code';
      }
    }
    return validator?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    if (hideWhenNotRequired && !country.postalCode) {
      return const SizedBox.shrink();
    }

    final helperText = decoration.helperText ??
        (!country.postalCode && showOptionalHelperText
            ? (optionalHelperTextBuilder != null
                ? optionalHelperTextBuilder!(context, country)
                : 'Optional for ${country.alpha2}')
            : null);

    final formatters = <TextInputFormatter>[
      if (autoUppercase) _UpperCaseTextFormatter(),
      ...?inputFormatters,
    ];

    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initialValue : null,
      focusNode: focusNode,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      keyboardType: keyboardType,
      autovalidateMode: autovalidateMode,
      textInputAction: textInputAction,
      textAlign: textAlign,
      maxLength: maxLength,
      cursorColor: cursorColor,
      textCapitalization: autoUppercase
          ? TextCapitalization.characters
          : TextCapitalization.none,
      inputFormatters: formatters.isEmpty ? null : formatters,
      style: style,
      autofillHints: autofillHints,
      enableInteractiveSelection: enableInteractiveSelection,
      scrollPadding: scrollPadding,
      buildCounter: buildCounter,
      mouseCursor: mouseCursor,
      decoration: decoration.copyWith(helperText: helperText),
      onTap: onTap,
      onEditingComplete: onEditingComplete,
      onChanged: onChanged,
      onSaved: onSaved,
      onFieldSubmitted: onFieldSubmitted,
      validator: (value) => _validate(context, value),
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
