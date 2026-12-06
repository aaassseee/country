# flutter_country_widget

Flutter pre-defined widget for [country](https://pub.dartlang.org/packages/country),
generated country class by using [countries](https://github.com/countries/countries).

This package re-exports `package:flutter_country_utility/flutter_country_utility.dart`,
so importing it also gives you `Country`, `Countries` and the
[flutter_country_utility](https://pub.dartlang.org/packages/flutter_country_utility)
extensions.

## Which package should I use?

This package is the Flutter widget layer on top of
[`flutter_country_utility`](https://pub.dartlang.org/packages/flutter_country_utility),
which it depends on.

| Package                                                                              | Pub                                                                                                                                   | Use it when                                                                     |
| ------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------- |
| [country](https://pub.dartlang.org/packages/country)                                 | [![pub package](https://img.shields.io/pub/v/country.svg)](https://pub.dartlang.org/packages/country)                                 | You need country data in a Dart or Flutter app                                  |
| [country_subdivision](https://pub.dartlang.org/packages/country_subdivision)         | [![pub package](https://img.shields.io/pub/v/country_subdivision.svg)](https://pub.dartlang.org/packages/country_subdivision)         | You also need ISO 3166-2 subdivisions (states, provinces, ...)                  |
| [flutter_country_utility](https://pub.dartlang.org/packages/flutter_country_utility) | [![pub package](https://img.shields.io/pub/v/flutter_country_utility.svg)](https://pub.dartlang.org/packages/flutter_country_utility) | You are in Flutter and need helpers, such as `isoLocalizedShortName`            |
| **flutter_country_widget** (this package)                                            | [![pub package](https://img.shields.io/pub/v/flutter_country_widget.svg)](https://pub.dartlang.org/packages/flutter_country_widget)   | You are in Flutter and want ready-made widgets, such as `CountryDropdownButton` |
| [country_generator](https://pub.dartlang.org/packages/country_generator)             | [![pub package](https://img.shields.io/pub/v/country_generator.svg)](https://pub.dartlang.org/packages/country_generator)             | You want to generate the classes yourself (`dev_dependencies` only)             |

## Getting Started

### Install

Add the following lines in your pubspec.yaml file

```yaml
dependencies:
  flutter_country_widget: ^latest_version
```

[![pub package](https://img.shields.io/pub/v/flutter_country_widget.svg)](https://pub.dartlang.org/packages/flutter_country_widget)

## API

### CountryDropdownButton.predefined

Pre-defined layouts are selected with `CountryDropDownButtonType`: `name`,
`callingCode` or `currency`.

```dart
CountryDropdownButton.predefined(
  type: CountryDropDownButtonType.name,
  onChanged: (value) {},
  hint: const Text('Please select a country'),
),

CountryDropdownButton.predefined(
  type: CountryDropDownButtonType.callingCode,
  onChanged: (value) {},
  hint: const Text('Phone code'),
),

CountryDropdownButton.predefined(
  type: CountryDropDownButtonType.currency,
  onChanged: (value) {},
  hint: const Text('Currency'),
),
```

- `showFlagEmoji` (default `true`): prefix each item with the flag emoji
- `selectableCountries` (default `Countries.values`): restrict the selectable list
- `initialCountry`: the country selected before any user interaction

### CountryDropdownButton

Build your own layout with `itemBuilder`.

```dart
CountryDropdownButton(
  initialCountry: Countries.hkg,
  onChanged: (value) {},
  itemBuilder: (context, country) => Text(
    '${country.flagEmoji} '
    '${country.isoLocalizedShortName(Localizations.localeOf(context))}',
  ),
),
```

## Maintainer

[Jack Liu](https://github.com/aaassseee)
