# country

A monorepo providing generated country classes and ISO 3166-2 subdivision
classes, generated with country_generator
using [countries](https://github.com/countries/countries).

[//]: # ([![Release Status]&#40;https://github.com/aaassseee/screen_brightness/actions/workflows/screen_brightness.yml/badge.svg&#41;]&#40;https://github.com/aaassseee/screen_brightness/actions/workflows/screen_brightness.yml&#41;)

[//]: # ([![codecov]&#40;https://codecov.io/gh/aaassseee/screen_brightness/branch/master/graph/badge.svg?token=M6U0LQZ8SG&#41;]&#40;https://codecov.io/gh/aaassseee/screen_brightness&#41;)

## Which package should I use?

- **[country](country)** - the base package, pure Dart with no Flutter
  dependency. Start here if you need country data at all.
- **[country_subdivision](country_subdivision)** - add this on top of `country`
  only when you need ISO 3166-2 subdivisions (states, provinces, ...). The
  subdivision data is no longer shipped inside `country`.
- **[flutter_country_utility](flutter_country_utility)** - Flutter only. Adds
  extension functions and utilities on the `country` classes, including
  localized names, fast lookup/search (`CountryUtils`), phone/postal/address
  formatting, geo distance, VAT, and iterable helpers. It already depends on
  `country`, so `country` does not have to be added twice.
- **[flutter_country_widget](flutter_country_widget)** - Flutter only. Provides
  ready-made, customizable widgets including searchable pickers, multi-picker,
  phone and postal code form fields, `CountryDropdownMenu`, vector
  `CountryFlag`, `CountryChipList`, `CountryDropdownButton`, and
  `CountryWidgetTheme`. It already depends on `flutter_country_utility`.
- **[country_generator](country_generator)** - only needed as a
  `dev_dependencies` entry when you want to generate the country or subdivision
  classes yourself from the `countries` data.

## Package

| Package                                            | Pub                                                                                                                                   | Description                                                            | Use it when                                                                   |
| -------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------- | ----------------------------------------------------------------------------- |
| [country](country)                                 | [![pub package](https://img.shields.io/pub/v/country.svg)](https://pub.dartlang.org/packages/country)                                 | Generated `Country` class and the `Countries` constant list            | You need country data in a Dart or Flutter app                                |
| [country_subdivision](country_subdivision)         | [![pub package](https://img.shields.io/pub/v/country_subdivision.svg)](https://pub.dartlang.org/packages/country_subdivision)         | Generated ISO 3166-2 `CountrySubdivision` classes                      | You also need state / province data                                           |
| [flutter_country_utility](flutter_country_utility) | [![pub package](https://img.shields.io/pub/v/flutter_country_utility.svg)](https://pub.dartlang.org/packages/flutter_country_utility) | Flutter extensions and utilities (`CountryUtils`, phone/postal/geo/VAT) | You are in Flutter and need localized names, search, lookup, or other helpers |
| [flutter_country_widget](flutter_country_widget)   | [![pub package](https://img.shields.io/pub/v/flutter_country_widget.svg)](https://pub.dartlang.org/packages/flutter_country_widget)   | Customizable Flutter widgets (pickers, form fields, dropdowns, flags)  | You are in Flutter and want ready-made country pickers, fields, or flags      |
| [country_generator](country_generator)             | [![pub package](https://img.shields.io/pub/v/country_generator.svg)](https://pub.dartlang.org/packages/country_generator)             | `build_runner` generator producing the country and subdivision classes | You want to generate the classes yourself (`dev_dependencies` only)           |

## Install

Add the packages you need in your pubspec.yaml file, using
`^latest_version` (see the badge of each package above).

```yaml
dependencies:
  # base country data, required for everything below
  country: ^latest_version

  # only if you need ISO 3166-2 subdivision data
  country_subdivision: ^latest_version

  # only for Flutter apps
  flutter_country_utility: ^latest_version
  flutter_country_widget: ^latest_version

dev_dependencies:
  # only if you want to generate the classes yourself
  build_runner: ^latest_version
  country_generator: ^latest_version
```

Every package can also be used on its own, so only add the lines you actually
need; the Flutter packages pull in the packages they depend on.

## Maintainer

[Jack Liu](https://github.com/aaassseee)
