# flutter_country_utility

Flutter extension functions for [country](https://pub.dartlang.org/packages/country),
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
| **flutter_country_utility** (this package)                                         | [![pub package](https://img.shields.io/pub/v/flutter_country_utility.svg)](https://pub.dartlang.org/packages/flutter_country_utility) | You are in Flutter and need helpers, such as `isoLocalizedShortName`            |
| [flutter_country_widget](https://pub.dartlang.org/packages/flutter_country_widget) | [![pub package](https://img.shields.io/pub/v/flutter_country_widget.svg)](https://pub.dartlang.org/packages/flutter_country_widget)   | You are in Flutter and want ready-made widgets, such as `CountryDropdownButton` |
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

#### Short name by locale

```dart
import 'package:flutter_country_utility/flutter_country_utility.dart';

String shortName(Country country) {
  // omit [locale] to use PlatformDispatcher.instance.locale
  return country.isoLocalizedShortName(const Locale('zh', 'HK'));
}

String? maybeShortName(Country country) {
  // null instead of an exception when no short name exists for the locale
  return country.isoLocalizedShortNameOrNull(const Locale('zh', 'HK'));
}
```

| Method                                          | Description                                                               |
| ----------------------------------------------- | ------------------------------------------------------------------------- |
| `isoLocalizedShortName([Locale? locale])`       | Short name by locale, throws `ArgumentError` when no short name was found |
| `isoLocalizedShortNameOrNull([Locale? locale])` | Short name by locale, returns `null` when no short name was found         |
| `getIsoShortNameByLocale([Locale? locale])`     | Deprecated, use `isoLocalizedShortName`                                   |
| `tryGetIsoShortNameByLocale([Locale? locale])`  | Deprecated, use `isoLocalizedShortNameOrNull`                             |

#### Country by locale

```dart
import 'package:flutter_country_utility/flutter_country_utility.dart';

final Country? country = const Locale('zh', 'HK').toCountry; // Countries.hkg
```

`Locale.toCountry` matches the locale `countryCode` against `Countries.values`
and returns `null` when nothing matches.

## Maintainer

[Jack Liu](https://github.com/aaassseee)
