import 'dart:ui';

import 'package:country/country.dart';

import 'country_utils.dart';

extension CountryExtension on Country {
  @Deprecated('function name deprecated, use isoLocalizedShortName instead')
  String getIsoShortNameByLocale([Locale? locale]) =>
      isoLocalizedShortName(locale);

  @Deprecated(
      'function name deprecated, use isoLocalizedShortNameOrNull instead')
  String? tryGetIsoShortNameByLocale([Locale? locale]) =>
      isoLocalizedShortNameOrNull(locale);

  /// Quick way to get country short name by dart:ui locale.
  ///
  /// Throws [ArgumentError] when could not find any country short name.
  ///
  /// The default locale is [PlatformDispatcher.instance.locale].
  String isoLocalizedShortName([Locale? locale]) {
    final shortName = isoLocalizedShortNameOrNull(locale);
    if (shortName == null) {
      throw ArgumentError('Invalid locale');
    }

    return shortName;
  }

  /// Quick way to get country short name by dart:ui locale.
  ///
  /// The default locale is [PlatformDispatcher.instance.locale].
  String? isoLocalizedShortNameOrNull([Locale? locale]) {
    locale ??= PlatformDispatcher.instance.locale;

    final languageCode = locale.languageCode;
    final scriptCode = locale.scriptCode;
    final countryCode = locale.countryCode;

    return isoShortNameByLocale[[
          languageCode,
          if (scriptCode != null) scriptCode,
          if (countryCode != null) countryCode,
        ].join('_')] ??
        isoShortNameByLocale[[
          languageCode,
          if (countryCode != null) countryCode,
        ].join('_')] ??
        isoShortNameByLocale[languageCode];
  }

  /// Safely returns the localized short name for [locale], falling back to
  /// [isoShortName] when no localization exists for [locale].
  ///
  /// Unlike [isoLocalizedShortName], this never throws [ArgumentError], making
  /// it safe to use directly in Flutter UI widgets.
  String isoLocalizedShortNameOrDefault([Locale? locale]) {
    return isoLocalizedShortNameOrNull(locale) ?? isoShortName;
  }

  /// International calling code prefixed with `+` (e.g. `'+1'`, `'+852'`).
  String get dialCode => '+$countryCode';

  /// Normalized national trunk prefix, returning `null` when [nationalPrefix]
  /// is `null`, empty, or `'None'`.
  String? get normalizedNationalPrefix {
    final prefix = nationalPrefix?.trim();
    if (prefix == null || prefix.isEmpty || prefix.toLowerCase() == 'none') {
      return null;
    }
    return prefix;
  }

  /// Normalized international call prefix, returning `null` when
  /// [internationalPrefix] is `null`, empty, or `'None'`.
  String? get normalizedInternationalPrefix {
    final prefix = internationalPrefix?.trim();
    if (prefix == null || prefix.isEmpty || prefix.toLowerCase() == 'none') {
      return null;
    }
    return prefix;
  }

  /// Whether this country uses kilometres (`DistanceUnit.kilometres`).
  bool get usesMetric => distanceUnit == DistanceUnit.kilometres;

  /// Whether this country uses miles (`DistanceUnit.miles`).
  bool get usesImperial => distanceUnit == DistanceUnit.miles;

  /// Primary [Locale] derived from the first official language and [alpha2],
  /// or `null` if [languagesOfficial] is empty.
  Locale? get primaryLocale =>
      languagesOfficial.isEmpty ? null : Locale(languagesOfficial.first, alpha2);

  /// [Locale] entries built from [languagesOfficial] and [alpha2].
  List<Locale> get officialLocales =>
      [for (final lang in languagesOfficial) Locale(lang, alpha2)];

  /// [Locale] entries built from [languagesSpoken] and [alpha2].
  List<Locale> get spokenLocales =>
      [for (final lang in languagesSpoken) Locale(lang, alpha2)];

  /// Returns an anchored [RegExp] for validating postal codes in this country,
  /// or `null` if this country does not use postal codes or has no format.
  RegExp? postalCodeRegExp({bool caseSensitive = false}) {
    final format = postalCodeFormat;
    if (!postalCode || format == null || format.isEmpty) {
      return null;
    }
    try {
      return RegExp('^(?:$format)\$', caseSensitive: caseSensitive);
    } on FormatException {
      return null;
    }
  }

  /// Validates [input] against this country's [postalCodeFormat].
  ///
  /// - When [postalCode] is `false`, returns `true` only if [input] is blank
  ///   (trimmed empty).
  /// - When [postalCode] is `true` and [postalCodeFormat] is available, matches
  ///   the full trimmed [input] against [postalCodeRegExp].
  /// - When [postalCode] is `true` and [postalCodeFormat] is missing, returns
  ///   `true` if trimmed [input] is non-empty.
  bool isValidPostalCode(String input, {bool caseSensitive = false}) {
    final trimmed = input.trim();
    if (!postalCode) {
      return trimmed.isEmpty;
    }
    if (trimmed.isEmpty) {
      return false;
    }
    final regex = postalCodeRegExp(caseSensitive: caseSensitive);
    if (regex == null) {
      return true;
    }
    return regex.hasMatch(trimmed);
  }

  static final RegExp _addressTokenPattern = RegExp(
    r'\{\{(?:recipient|street|city|region_short|region|postalcode|country)\}\}',
  );
  static final RegExp _nonDigitsPattern = RegExp(r'\D');
  static final RegExp _whitespacePattern = RegExp(r'[ \t]+');
  static final RegExp _leadingPlusPattern = RegExp(r'^\(?\s*\+');

  /// Validates whether [phoneNumber] has a valid national significant number
  /// length according to [nationalNumberLengths].
  ///
  /// Accepts formatted input (spaces, hyphens, parentheses), optional leading
  /// `+$countryCode`, and optional leading [normalizedNationalPrefix].
  bool isValidNationalNumberLength(String phoneNumber) {
    final extracted = _extractNationalDigits(phoneNumber);
    if (extracted == null || extracted.digits.isEmpty) {
      return false;
    }
    final digits = extracted.digits;
    if (nationalNumberLengths.isEmpty) {
      return true;
    }
    if (nationalNumberLengths.contains(digits.length)) {
      return true;
    }
    final trunk = normalizedNationalPrefix?.replaceAll(_nonDigitsPattern, '');
    if (trunk != null && trunk.isNotEmpty && digits.startsWith(trunk)) {
      final withoutTrunk = digits.substring(trunk.length);
      return nationalNumberLengths.contains(withoutTrunk.length);
    }
    return false;
  }

  /// Formats [phoneNumber] into an E.164 international phone string
  /// (e.g. `'+85291234567'`, `'+447911123456'`), or returns `null` if no digits
  /// are present or if [phoneNumber] begins with a `+` calling code for a
  /// different country.
  ///
  /// Strips formatting characters, handles an existing leading `+$countryCode`,
  /// and removes a leading [normalizedNationalPrefix] when applicable.
  String? formatE164(String phoneNumber) {
    final extracted = _extractNationalDigits(phoneNumber);
    if (extracted == null || extracted.digits.isEmpty) {
      return null;
    }
    var digits = extracted.digits;

    final trunk = normalizedNationalPrefix?.replaceAll(_nonDigitsPattern, '');
    if (trunk != null && trunk.isNotEmpty && digits.startsWith(trunk)) {
      final strippedLength = digits.length - trunk.length;
      if (strippedLength == 0) {
        return null;
      }
      final shouldStripTrunk = !extracted.hasInternationalPrefix ||
          trunk == '0' ||
          !nationalNumberLengths.contains(digits.length);
      if (shouldStripTrunk &&
          (nationalNumberLengths.isEmpty ||
              nationalNumberLengths.contains(strippedLength))) {
        digits = digits.substring(trunk.length);
      }
    }

    return digits.isEmpty ? null : '+$countryCode$digits';
  }

  ({String digits, bool hasInternationalPrefix})? _extractNationalDigits(
    String phoneNumber,
  ) {
    final trimmed = phoneNumber.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    final hasPlus = _leadingPlusPattern.hasMatch(trimmed);
    final digits = trimmed.replaceAll(_nonDigitsPattern, '');
    if (digits.isEmpty) {
      return null;
    }
    if (hasPlus) {
      if (!digits.startsWith(countryCode)) {
        return null;
      }
      final national = digits.substring(countryCode.length);
      return national.isEmpty
          ? null
          : (digits: national, hasInternationalPrefix: true);
    }
    final intlPrefix =
        normalizedInternationalPrefix?.replaceAll(_nonDigitsPattern, '');
    if (intlPrefix != null &&
        intlPrefix.isNotEmpty &&
        digits.startsWith('$intlPrefix$countryCode')) {
      final national = digits.substring(intlPrefix.length + countryCode.length);
      return national.isEmpty
          ? null
          : (digits: national, hasInternationalPrefix: true);
    }
    return (digits: digits, hasInternationalPrefix: false);
  }

  /// Formats a postal address using this country's [addressFormat] template,
  /// collapsing missing fields and empty lines cleanly.
  ///
  /// When [addressFormat] is `null`, falls back to a standard multi-line
  /// address layout. When [includeCountry] is `true` (default), `{{country}}`
  /// defaults to [countryName] or [isoLocalizedShortNameOrDefault].
  String formatAddress({
    String? recipient,
    String? street,
    String? city,
    String? region,
    String? regionShort,
    String? postalCode,
    String? countryName,
    bool includeCountry = true,
    Locale? locale,
  }) {
    const fallbackTemplate =
        '{{recipient}}\n{{street}}\n{{city}} {{region}} {{postalcode}}\n{{country}}';
    final template = addressFormat ?? fallbackTemplate;
    final resolvedCountry = includeCountry
        ? (countryName ?? isoLocalizedShortNameOrDefault(locale))
        : '';

    final trimmedRegion = region?.trim() ?? '';
    final trimmedRegionShort = regionShort?.trim() ?? '';

    final replacements = <String, String>{
      '{{recipient}}': recipient?.trim() ?? '',
      '{{street}}': street?.trim() ?? '',
      '{{city}}': city?.trim() ?? '',
      '{{region}}':
          trimmedRegion.isNotEmpty ? trimmedRegion : trimmedRegionShort,
      '{{region_short}}':
          trimmedRegionShort.isNotEmpty ? trimmedRegionShort : trimmedRegion,
      '{{postalcode}}': postalCode?.trim() ?? '',
      '{{country}}': resolvedCountry.trim(),
    };

    final lines = <String>[];
    for (final rawLine in template.split('\n')) {
      var hadToken = false;
      var hadNonEmptyToken = false;
      final rendered = rawLine.replaceAllMapped(_addressTokenPattern, (match) {
        hadToken = true;
        final value = replacements[match.group(0)] ?? '';
        if (value.isNotEmpty) {
          hadNonEmptyToken = true;
        }
        return value;
      });
      if (hadToken && !hadNonEmptyToken) {
        continue;
      }
      final cleaned = rendered.replaceAll(_whitespacePattern, ' ').trim();
      if (cleaned.isNotEmpty) {
        lines.add(cleaned);
      }
    }

    return lines.join('\n');
  }

  /// Returns `true` if this country matches [query] across its ISO codes,
  /// calling code, currency code, official/localized/unofficial names, or flag
  /// emoji.
  bool matchesQuery(String query, {Locale? locale}) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      return true;
    }

    if (query.trim() == flagEmoji) {
      return true;
    }

    if (alpha2.toLowerCase().contains(normalized) ||
        alpha3.toLowerCase().contains(normalized) ||
        number.contains(normalized) ||
        countryCode.contains(normalized) ||
        dialCode.contains(normalized) ||
        currencyCode.toLowerCase().contains(normalized) ||
        (altCurrency?.toLowerCase().contains(normalized) ?? false) ||
        isoShortName.toLowerCase().contains(normalized) ||
        isoLongName.toLowerCase().contains(normalized)) {
      return true;
    }

    final localizedName = isoLocalizedShortNameOrNull(locale);
    if (localizedName != null &&
        localizedName.toLowerCase().contains(normalized)) {
      return true;
    }

    for (final alias in unofficialNames) {
      if (alias.toLowerCase().contains(normalized)) {
        return true;
      }
    }

    return false;
  }
}

extension LocaleExtension on Locale {
  /// Quick way to convert locale to country (O(1), case-insensitive).
  Country? get toCountry {
    final code = countryCode;
    return code == null ? null : CountryUtils.fromAlpha2(code);
  }

  /// Returns `true` if this locale's [countryCode] matches [country.alpha2]
  /// (case-insensitive).
  bool matchesCountry(Country country) {
    final code = countryCode;
    if (code == null || code.isEmpty) {
      return false;
    }
    return code.toUpperCase() == country.alpha2;
  }
}
