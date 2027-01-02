# flutter_country_utility

Flutter extension functions and utilities for [country](https://pub.dartlang.org/packages/country),
generated country class by using [countries](https://github.com/countries/countries).

This package re-exports `package:country/country.dart`, so importing it also gives
you `Country` and the `Countries` list.

## Which package should I use?

This package is the Flutter helper layer on top of
[`country`](https://pub.dartlang.org/packages/country); it does not require a
Flutter widget layer.

| Package                                                                            | Pub                                                                                                                                   | Use it when                                                                     |
| ---------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------- |
| [country](https://pub.dartlang.org/packages/country)                               | [![pub package](https://img.shields.io/pub/v/country.svg)](https://pub.dartlang.org/packages/country)                                 | You need country data in a Dart or Flutter app                                  |
| [country_subdivision](https://pub.dartlang.org/packages/country_subdivision)       | [![pub package](https://img.shields.io/pub/v/country_subdivision.svg)](https://pub.dartlang.org/packages/country_subdivision)         | You also need ISO 3166-2 subdivisions (states, provinces, ...)                  |
| **flutter_country_utility** (this package)                                         | [![pub package](https://img.shields.io/pub/v/flutter_country_utility.svg)](https://pub.dartlang.org/packages/flutter_country_utility) | You are in Flutter and need helpers (localized names, search, phone/postal/geo/VAT) |
| [flutter_country_widget](https://pub.dartlang.org/packages/flutter_country_widget) | [![pub package](https://img.shields.io/pub/v/flutter_country_widget.svg)](https://pub.dartlang.org/packages/flutter_country_widget)   | You are in Flutter and want ready-made country pickers, form fields, dropdowns, or flags |
| [country_generator](https://pub.dartlang.org/packages/country_generator)           | [![pub package](https://img.shields.io/pub/v/country_generator.svg)](https://pub.dartlang.org/packages/country_generator)             | You want to generate the classes yourself (`dev_dependencies` only)             |

## Getting Started

### Install

Add the following lines in your pubspec.yaml file

```yaml
dependencies:
  flutter_country_utility: ^latest_version
```

[![pub package](https://img.shields.io/pub/v/flutter_country_utility.svg)](https://pub.dartlang.org/packages/flutter_country_utility)

### API

#### Localized short name & `BuildContext` helpers

```dart
import 'package:flutter_country_utility/flutter_country_utility.dart';

String shortName(Country country) {
  // omit [locale] to use PlatformDispatcher.instance.locale
  return country.isoLocalizedShortName(const Locale('zh', 'HK'));
}

String safeShortName(Country country) {
  // falls back to country.isoShortName instead of throwing
  return country.isoLocalizedShortNameOrDefault(const Locale('zh', 'HK'));
}

// Inside a Widget's build(BuildContext context):
final Country? activeCountry = context.currentCountry;
final String label = context.localizedCountryName(Countries.jpn);
```

| Method                                             | Description                                                                |
| -------------------------------------------------- | -------------------------------------------------------------------------- |
| `isoLocalizedShortName([Locale? locale])`          | Short name by locale, throws `ArgumentError` when no short name was found  |
| `isoLocalizedShortNameOrNull([Locale? locale])`    | Short name by locale, returns `null` when no short name was found          |
| `isoLocalizedShortNameOrDefault([Locale? locale])` | Short name by locale, falls back to `isoShortName` instead of throwing     |
| `context.currentLocale`                            | Active locale from `Localizations.maybeLocaleOf` or `PlatformDispatcher`   |
| `context.currentCountry`                           | Resolves the active `Country?` from `context.currentLocale`                |
| `context.localizedCountryName(Country)`            | Safely returns the localized short name using `context.currentLocale`      |
| `getIsoShortNameByLocale([Locale? locale])`        | Deprecated, use `isoLocalizedShortName`                                    |
| `tryGetIsoShortNameByLocale([Locale? locale])`     | Deprecated, use `isoLocalizedShortNameOrNull`                              |

#### Fast lookup, parsing & search (`CountryUtils`)

```dart
final us = CountryUtils.fromAlpha2('us');             // Countries.usa (O(1))
final jp = CountryUtils.fromAlpha3('JPN');            // Countries.jpn (O(1))
final af = CountryUtils.fromNumber('4');              // Countries.afg (zero-padded)
final gb = CountryUtils.fromCode('826');              // alpha2 / alpha3 / numeric
final hk = CountryUtils.fromFlagEmoji('🇭🇰');          // Countries.hkg
final phone = CountryUtils.fromPhoneNumber('+1 242 555 0100'); // Countries.bhs (NANP aware)
final euro = CountryUtils.fromCurrencyCode('EUR');    // All EUR countries
final matches = CountryUtils.search('united');        // Relevance-ranked search
final parsed = CountryUtils.parse('Deutschland');     // Swiss-army parser
final device = CountryUtils.deviceCountry();          // Current device country
```

#### Phone, postal code & address helpers

```dart
Countries.hkg.dialCode;                               // '+852'
Countries.gbr.formatE164('07911 123456');             // '+447911123456'
Countries.usa.isValidNationalNumberLength('415-555-0123'); // true
Countries.gbr.isValidPostalCode('SW1A 1AA');          // true
Countries.usa.formatAddress(
  recipient: 'Jane Doe',
  street: '1600 Amphitheatre Pkwy',
  city: 'Mountain View',
  regionShort: 'CA',
  postalCode: '94043',
);
```

#### Geo & VAT helpers

```dart
// Haversine distance & bounding-box lookup
final km = Countries.gbr.distanceTo(Countries.fra);
final inside = Countries.jpn.containsCoordinate(35.6762, 139.6503);
final byCoords = CountryUtils.fromCoordinate(35.6762, 139.6503); // Countries.jpn
final nearest = CountryUtils.nearestTo(35.6762, 139.6503);       // Countries.jpn

// VAT calculation
final tax = Countries.deu.calculateVat(100);          // 19.0
final gross = Countries.deu.addVat(100);              // 119.0
final net = Countries.deu.vatRates!.netFromGross(119); // 100.0
```

#### Composable filtering, sorting & grouping (`Iterable<Country>`)

```dart
final list = Countries.values
    .whereEuMember()
    .exclude([Countries.deu])
    .sortedByName(const Locale('en', 'US'))
    .prioritize([Countries.fra, Countries.ita]);

final sections = Countries.values.groupByFirstLetter(const Locale('en', 'US'));
```

#### Country by locale

```dart
final Country? country = const Locale('zh', 'HK').toCountry; // Countries.hkg
final bool isHk = const Locale('zh', 'HK').matchesCountry(Countries.hkg); // true
```

## Maintainer

[Jack Liu](https://github.com/aaassseee)
