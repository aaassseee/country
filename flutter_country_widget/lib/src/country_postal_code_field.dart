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
/// validates input against [Country.postalCodeFormat], re-validates when
/// [country] changes, adapts when a country does not use postal codes, and
/// inherits message defaults from [CountryWidgetTheme].
class CountryPostalCodeField extends StatefulWidget {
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
    this.isRequired = true,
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
    this.autofillHints = const [AutofillHints.postalCode],
    this.enableInteractiveSelection,
    this.scrollPadding = const EdgeInsets.all(20),
    this.buildCounter,
    this.mouseCursor,
    this.locale,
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

  /// When `true` (default) and [validateFormat] is `true`, requires a non-empty
  /// value for countries where [Country.postalCode] is `true`.
  ///
  /// Set to `false` to validate format only when the user enters a non-empty
  /// value.
  final bool isRequired;

  /// Whether postal code regex validation should be case-sensitive.
  final bool caseSensitiveValidation;

  /// When `true` and [Country.postalCode] is `false`, hides the text field
  /// while still notifying [onSaved] with `''` on `Form.save()`.
  final bool hideWhenNotRequired;

  /// When `true` (default), automatically uppercases entered letters (helpful
  /// for alphanumeric postal codes such as UK and Canada).
  final bool autoUppercase;

  /// Whether to automatically display helper text when [Country.postalCode] is
  /// `false` and neither [InputDecoration.helperText] nor
  /// [InputDecoration.helper] is set.
  final bool showOptionalHelperText;

  /// Custom helper text generator for countries where [Country.postalCode] is
  /// `false`.
  final CountryOptionalHelperTextBuilder? optionalHelperTextBuilder;

  /// Error message shown when [Country.postalCode] is `true`, [isRequired] is
  /// `true`, and the input is empty. Falls back to
  /// [CountryWidgetTheme.postalCodeRequiredMessage].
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

  /// Vertical text alignment inside the postal code input.
  final TextAlignVertical? textAlignVertical;

  /// Text direction for the postal code input.
  final TextDirection? textDirection;

  /// Optional maximum character length.
  final int? maxLength;

  /// Cursor color.
  final Color? cursorColor;

  /// Cursor width.
  final double cursorWidth;

  /// Cursor height.
  final double? cursorHeight;

  /// Cursor radius.
  final Radius? cursorRadius;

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

  /// Optional [Locale] override for default optional helper text.
  final Locale? locale;

  @override
  State<CountryPostalCodeField> createState() => _CountryPostalCodeFieldState();
}

class _CountryPostalCodeFieldState extends State<CountryPostalCodeField> {
  static const _upperCaseFormatter = _UpperCaseTextFormatter();

  final GlobalKey<FormFieldState<String>> _fieldKey =
      GlobalKey<FormFieldState<String>>();

  @override
  void didUpdateWidget(covariant CountryPostalCodeField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final rulesChanged = widget.country.alpha2 != oldWidget.country.alpha2 ||
        widget.validateFormat != oldWidget.validateFormat ||
        widget.isRequired != oldWidget.isRequired ||
        widget.caseSensitiveValidation != oldWidget.caseSensitiveValidation;
    final becameVisibleWithControllerText = oldWidget.hideWhenNotRequired &&
        !oldWidget.country.postalCode &&
        widget.country.postalCode &&
        widget.autovalidateMode == AutovalidateMode.onUserInteraction &&
        (widget.controller?.text.isNotEmpty ?? false);

    if (rulesChanged || becameVisibleWithControllerText) {
      final fieldState = _fieldKey.currentState;
      final shouldRevalidate = becameVisibleWithControllerText ||
          (fieldState != null &&
              (fieldState.hasError ||
                  widget.autovalidateMode == AutovalidateMode.always ||
                  (widget.autovalidateMode ==
                          AutovalidateMode.onUserInteraction &&
                      (fieldState.value?.isNotEmpty ?? false))));
      if (shouldRevalidate) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _fieldKey.currentState?.validate();
        });
      }
    }
  }

  String? _validate(BuildContext context, String? value) {
    final trimmed = value?.trim() ?? '';
    if (widget.validateFormat && widget.country.postalCode) {
      final countryTheme = CountryWidgetTheme.maybeOf(context);
      if (trimmed.isEmpty) {
        if (widget.isRequired) {
          return widget.requiredMessage ??
              countryTheme?.postalCodeRequiredMessage ??
              'Postal code is required';
        }
      } else if (!widget.country.isValidPostalCode(
        trimmed,
        caseSensitive: widget.caseSensitiveValidation,
      )) {
        return widget.invalidFormatMessage ??
            countryTheme?.invalidPostalCodeMessage ??
            'Invalid postal code';
      }
    }
    return widget.validator?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.hideWhenNotRequired && !widget.country.postalCode) {
      return Offstage(
        offstage: true,
        child: FormField<String>(
          initialValue: '',
          onSaved: (_) => widget.onSaved?.call(''),
          builder: (_) => const SizedBox.shrink(),
        ),
      );
    }

    final effectiveLocale = widget.locale ?? context.currentLocale;
    final helperText = (widget.decoration.helper == null &&
            widget.decoration.helperText == null &&
            !widget.country.postalCode &&
            widget.showOptionalHelperText)
        ? (widget.optionalHelperTextBuilder != null
            ? widget.optionalHelperTextBuilder!(context, widget.country)
            : 'Optional for ${widget.country.isoLocalizedShortNameOrDefault(effectiveLocale)}')
        : null;

    final effectiveDecoration = helperText != null
        ? widget.decoration.copyWith(helperText: helperText)
        : widget.decoration;

    final formatters = <TextInputFormatter>[
      if (widget.autoUppercase) _upperCaseFormatter,
      ...?widget.inputFormatters,
    ];

    final effectiveInitialValue = widget.controller == null
        ? (widget.autoUppercase
            ? widget.initialValue?.toUpperCase()
            : widget.initialValue)
        : null;

    return TextFormField(
      key: _fieldKey,
      controller: widget.controller,
      initialValue: effectiveInitialValue,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      keyboardType: widget.keyboardType,
      autovalidateMode: widget.autovalidateMode,
      textInputAction: widget.textInputAction,
      textAlign: widget.textAlign,
      textAlignVertical: widget.textAlignVertical,
      textDirection: widget.textDirection,
      maxLength: widget.maxLength,
      cursorColor: widget.cursorColor,
      cursorWidth: widget.cursorWidth,
      cursorHeight: widget.cursorHeight,
      cursorRadius: widget.cursorRadius,
      textCapitalization: widget.autoUppercase
          ? TextCapitalization.characters
          : TextCapitalization.none,
      inputFormatters: formatters.isEmpty ? null : formatters,
      style: widget.style,
      autofillHints: widget.autofillHints,
      enableInteractiveSelection: widget.enableInteractiveSelection,
      scrollPadding: widget.scrollPadding,
      buildCounter: widget.buildCounter,
      mouseCursor: widget.mouseCursor,
      decoration: effectiveDecoration,
      onTap: widget.onTap,
      onEditingComplete: widget.onEditingComplete,
      onChanged: widget.onChanged,
      onSaved: widget.onSaved,
      onFieldSubmitted: widget.onFieldSubmitted,
      validator: (value) => _validate(context, value),
    );
  }
}

class _UpperCaseTextFormatter extends TextInputFormatter {
  const _UpperCaseTextFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Avoid disrupting active IME composition (e.g. CJK / swipe keyboards).
    if (newValue.composing.isValid && !newValue.composing.isCollapsed) {
      return newValue;
    }

    final text = newValue.text;
    final upper = text.toUpperCase();
    if (upper == text) {
      return newValue;
    }

    if (upper.length == text.length) {
      return newValue.copyWith(text: upper);
    }

    int mapOffset(int offset) {
      if (offset < 0) return offset;
      final clamped = offset.clamp(0, text.length);
      return text.substring(0, clamped).toUpperCase().length;
    }

    return TextEditingValue(
      text: upper,
      selection: TextSelection(
        baseOffset: mapOffset(newValue.selection.baseOffset),
        extentOffset: mapOffset(newValue.selection.extentOffset),
        affinity: newValue.selection.affinity,
        isDirectional: newValue.selection.isDirectional,
      ),
      composing: TextRange.empty,
    );
  }
}
