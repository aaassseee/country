import 'dart:ui';

import 'package:country/country.dart';

import 'extension.dart';
import 'geo_extension.dart';

/// Fast lookup, parsing, search, and geolocation utilities for [Country].
abstract final class CountryUtils {
  static final Map<String, Country> _byAlpha2 = {
    for (final country in Countries.values) country.alpha2.toUpperCase(): country,
  };

  static final Map<String, Country> _byAlpha3 = {
    for (final country in Countries.values) country.alpha3.toUpperCase(): country,
  };

  static final Map<String, Country> _byNumber = {
    for (final country in Countries.values) country.number: country,
  };

  static final Map<String, List<Country>> _byCallingCode = _buildCallingCodeMap();

  static final Map<String, List<Country>> _byCurrencyCode = _buildCurrencyMap();

  static final RegExp _numericCodePattern = RegExp(r'^\d{1,3}$');
  static final RegExp _callingCodeStripPattern = RegExp(r'[\s\-()]');
  static final RegExp _phoneStripPattern = RegExp(r'[\s\-().]');
  static final RegExp _digitsOnlyPattern = RegExp(r'^\d+$');

  static final List<Country> _nanpCountries = [
    for (final country in Countries.values)
      if (country.countryCode == '1' &&
          country.nanpPrefix != null &&
          country.nanpPrefix!.startsWith('1'))
        country,
  ]..sort((a, b) => b.nanpPrefix!.length.compareTo(a.nanpPrefix!.length));

  static final List<String> _callingCodesByLengthDesc =
      _byCallingCode.keys.toList()..sort((a, b) => b.length.compareTo(a.length));

  /// Primary sovereign/default country for shared international calling codes.
  static const Map<String, String> _primaryCountryBySharedCallingCode = {
    '1': 'US',
    '7': 'RU',
    '39': 'IT',
    '44': 'GB',
    '47': 'NO',
    '61': 'AU',
    '212': 'MA',
    '262': 'RE',
    '590': 'GP',
    '599': 'CW',
  };

  static Map<String, List<Country>> _buildCallingCodeMap() {
    final map = <String, List<Country>>{};
    for (final country in Countries.values) {
      map.putIfAbsent(country.countryCode, () => <Country>[]).add(country);
    }
    return map.map((key, value) => MapEntry(key, List<Country>.unmodifiable(value)));
  }

  static Map<String, List<Country>> _buildCurrencyMap() {
    final map = <String, List<Country>>{};
    for (final country in Countries.values) {
      final code = country.currencyCode.toUpperCase();
      map.putIfAbsent(code, () => <Country>[]).add(country);
    }
    return map.map((key, value) => MapEntry(key, List<Country>.unmodifiable(value)));
  }

  /// Looks up a [Country] by ISO 3166-1 alpha-2 code (case-insensitive, O(1)).
  static Country? fromAlpha2(String alpha2) {
    final normalized = alpha2.trim().toUpperCase();
    if (normalized.length != 2) {
      return null;
    }
    return _byAlpha2[normalized];
  }

  /// Looks up a [Country] by ISO 3166-1 alpha-3 code (case-insensitive, O(1)).
  static Country? fromAlpha3(String alpha3) {
    final normalized = alpha3.trim().toUpperCase();
    if (normalized.length != 3) {
      return null;
    }
    return _byAlpha3[normalized];
  }

  /// Looks up a [Country] by ISO 3166-1 numeric code (O(1)).
  ///
  /// Automatically zero-pads numeric strings shorter than 3 digits (e.g. `'4'`
  /// resolves to `'004'`, Afghanistan).
  static Country? fromNumber(String number) {
    final normalized = number.trim();
    if (normalized.isEmpty || !_numericCodePattern.hasMatch(normalized)) {
      return null;
    }
    return _byNumber[normalized.padLeft(3, '0')];
  }

  /// Looks up a [Country] by alpha-2, alpha-3, or numeric ISO 3166-1 code.
  static Country? fromCode(String code) {
    final normalized = code.trim();
    if (normalized.isEmpty) {
      return null;
    }
    return fromAlpha2(normalized) ??
        fromAlpha3(normalized) ??
        fromNumber(normalized);
  }

  /// Decodes a flag emoji (e.g. `'🇭🇰'`, `'🇺🇸'`) back into its [Country].
  static Country? fromFlagEmoji(String emoji) {
    final runes = emoji.trim().runes.toList();
    if (runes.length != 2) {
      return null;
    }
    const regionalIndicatorBase = 0x1F1E6;
    const regionalIndicatorEnd = 0x1F1FF;
    final first = runes[0];
    final second = runes[1];
    if (first < regionalIndicatorBase ||
        first > regionalIndicatorEnd ||
        second < regionalIndicatorBase ||
        second > regionalIndicatorEnd) {
      return null;
    }
    final alpha2 = String.fromCharCodes([
      65 + (first - regionalIndicatorBase),
      65 + (second - regionalIndicatorBase),
    ]);
    return _byAlpha2[alpha2];
  }

  /// Returns all countries sharing [callingCode] (accepts optional leading `+`
  /// or `00`, e.g. `'+1'`, `'852'`, `'0044'`).
  static List<Country> fromCallingCode(String callingCode) {
    var normalized = callingCode.trim().replaceAll(_callingCodeStripPattern, '');
    if (normalized.startsWith('+')) {
      normalized = normalized.substring(1);
    } else if (normalized.startsWith('00')) {
      normalized = normalized.substring(2);
    }
    return _byCallingCode[normalized] ?? const [];
  }

  /// Infers the most likely [Country] from an international phone number
  /// (e.g. `'+852 9123 4567'`, `'+1 242 555 0100'`, `'0044 7911 123456'`).
  ///
  /// Uses longest calling-code prefix matching and NANP area-code prefixes
  /// (`nanpPrefix`) to disambiguate Caribbean/North American `+1` numbers.
  static Country? fromPhoneNumber(String phoneNumber) {
    var cleaned = phoneNumber.trim().replaceAll(_phoneStripPattern, '');
    if (cleaned.startsWith('+')) {
      cleaned = cleaned.substring(1);
    } else if (cleaned.startsWith('00')) {
      cleaned = cleaned.substring(2);
    }
    if (cleaned.isEmpty || !_digitsOnlyPattern.hasMatch(cleaned)) {
      return null;
    }

    // Disambiguate NANP (+1 + 3-digit area code) first.
    if (cleaned.startsWith('1') && cleaned.length >= 4) {
      for (final country in _nanpCountries) {
        if (cleaned.startsWith(country.nanpPrefix!)) {
          return country;
        }
      }
    }

    for (final code in _callingCodesByLengthDesc) {
      if (cleaned.startsWith(code)) {
        final candidates = _byCallingCode[code]!;
        if (candidates.length == 1) {
          return candidates.first;
        }
        final primaryAlpha2 = _primaryCountryBySharedCallingCode[code];
        if (primaryAlpha2 != null) {
          final primary = _byAlpha2[primaryAlpha2];
          if (primary != null) {
            return primary;
          }
        }
        return candidates.firstWhere(
          (c) => c.unMember,
          orElse: () => candidates.first,
        );
      }
    }

    return null;
  }

  /// Returns all countries using ISO 4217 [currencyCode] (case-insensitive).
  ///
  /// Set [includeAltCurrency] to `true` to also include countries where
  /// [Country.altCurrency] matches [currencyCode].
  static List<Country> fromCurrencyCode(
    String currencyCode, {
    bool includeAltCurrency = false,
  }) {
    final normalized = currencyCode.trim().toUpperCase();
    if (normalized.isEmpty) {
      return const [];
    }
    final primary = _byCurrencyCode[normalized] ?? const [];
    if (!includeAltCurrency) {
      return primary;
    }
    return [
      ...primary,
      for (final country in Countries.values)
        if (country.altCurrency?.toUpperCase() == normalized &&
            country.currencyCode.toUpperCase() != normalized)
          country,
    ];
  }

  /// Returns all countries where [languageCode] (e.g. `'en'`, `'fr'`, `'zh'`)
  /// is spoken.
  ///
  /// When [officialOnly] is `true` (default), checks [Country.languagesOfficial];
  /// otherwise checks both [Country.languagesOfficial] and
  /// [Country.languagesSpoken].
  static List<Country> fromLanguageCode(
    String languageCode, {
    bool officialOnly = true,
  }) {
    final normalized = languageCode.trim().toLowerCase();
    if (normalized.isEmpty) {
      return const [];
    }
    return [
      for (final country in Countries.values)
        if (country.languagesOfficial
                .any((lang) => lang.toLowerCase() == normalized) ||
            (!officialOnly &&
                country.languagesSpoken
                    .any((lang) => lang.toLowerCase() == normalized)))
          country,
    ];
  }

  /// Finds a [Country] by exact (case-insensitive) name match against
  /// [Country.isoShortName], [Country.isoLongName], its localized short name
  /// for [locale], or [Country.unofficialNames].
  static Country? fromName(String name, {Locale? locale}) {
    final normalized = name.trim().toLowerCase();
    if (normalized.isEmpty) {
      return null;
    }

    for (final country in Countries.values) {
      if (country.isoShortName.toLowerCase() == normalized ||
          country.isoLongName.toLowerCase() == normalized ||
          country.isoLocalizedShortNameOrNull(locale)?.toLowerCase() ==
              normalized) {
        return country;
      }
    }

    for (final country in Countries.values) {
      if (country.unofficialNames
          .any((alias) => alias.toLowerCase() == normalized)) {
        return country;
      }
    }

    return null;
  }

  /// Flexible Swiss-army parser that resolves [input] from a flag emoji,
  /// alpha-2, alpha-3, numeric ISO code, `+`-prefixed calling code / phone
  /// number, or exact country name.
  static Country? parse(String input, {Locale? locale}) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    if (trimmed.startsWith('+')) {
      return fromPhoneNumber(trimmed);
    }
    return fromFlagEmoji(trimmed) ??
        fromCode(trimmed) ??
        fromName(trimmed, locale: locale);
  }

  /// Returns the current device's [Country] based on
  /// [PlatformDispatcher.instance.locale], falling back to
  /// [PlatformDispatcher.instance.locales].
  static Country? deviceCountry() {
    final primary = PlatformDispatcher.instance.locale.toCountry;
    if (primary != null) {
      return primary;
    }
    for (final locale in PlatformDispatcher.instance.locales) {
      final country = locale.toCountry;
      if (country != null) {
        return country;
      }
    }
    return null;
  }

  /// Finds the [Country] whose geographic bounding box contains
  /// ([latitude], [longitude]).
  ///
  /// When multiple countries' bounding boxes overlap (e.g. neighboring
  /// countries or small territories inside larger boxes), prefers the country
  /// with the closest geographic center coordinate.
  static Country? fromCoordinate(
    double latitude,
    double longitude, {
    Iterable<Country> countries = Countries.values,
  }) {
    final target = Coordinate(latitude: latitude, longitude: longitude);
    Country? bestMatch;
    double bestDistance = double.infinity;

    for (final country in countries) {
      if (country.geo.boundary.contains(target)) {
        final distance = country.geo.coordinate.distanceTo(target);
        if (distance < bestDistance) {
          bestDistance = distance;
          bestMatch = country;
        }
      }
    }

    return bestMatch;
  }

  /// Returns the nearest [Country] to ([latitude], [longitude]) by Haversine
  /// distance to [GeoData.coordinate].
  ///
  /// Throws [StateError] if [countries] is empty.
  static Country nearestTo(
    double latitude,
    double longitude, {
    Iterable<Country> countries = Countries.values,
  }) {
    final target = Coordinate(latitude: latitude, longitude: longitude);
    Country? closest;
    double closestDistance = double.infinity;

    for (final country in countries) {
      final distance = country.geo.coordinate.distanceTo(target);
      if (distance < closestDistance) {
        closestDistance = distance;
        closest = country;
      }
    }

    if (closest == null) {
      throw StateError('Cannot find nearest country from an empty iterable.');
    }
    return closest;
  }

  /// Searches [countries] for [query] and returns results ranked by relevance:
  /// 1. Exact alpha-2 / alpha-3 / numeric / calling code / flag emoji / name match
  /// 2. Prefix match on localized or ISO short name
  /// 3. Substring match on any supported field (names, codes, currency, aliases)
  static List<Country> search(
    String query, {
    Iterable<Country> countries = Countries.values,
    Locale? locale,
  }) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return countries.toList();
    }
    final normalized = trimmed.toLowerCase();

    final exact = <Country>[];
    final prefix = <Country>[];
    final contains = <Country>[];

    for (final country in countries) {
      final localizedName =
          country.isoLocalizedShortNameOrNull(locale)?.toLowerCase();
      final shortName = country.isoShortName.toLowerCase();

      final isExact = trimmed == country.flagEmoji ||
          country.alpha2.toLowerCase() == normalized ||
          country.alpha3.toLowerCase() == normalized ||
          country.number == normalized ||
          country.countryCode == normalized ||
          country.dialCode == normalized ||
          country.currencyCode.toLowerCase() == normalized ||
          localizedName == normalized ||
          shortName == normalized;

      if (isExact) {
        exact.add(country);
        continue;
      }

      if ((localizedName != null && localizedName.startsWith(normalized)) ||
          shortName.startsWith(normalized) ||
          country.unofficialNames
              .any((alias) => alias.toLowerCase().startsWith(normalized))) {
        prefix.add(country);
        continue;
      }

      if (country.matchesQuery(trimmed, locale: locale)) {
        contains.add(country);
      }
    }

    return [...exact, ...prefix, ...contains];
  }
}
