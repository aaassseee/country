# country_generator

A generator for generating country in dart with [countries](https://github.com/countries/countries).

## Which package should I use?

This package is the `build_runner` generator which produces the
[`country`](https://pub.dartlang.org/packages/country) and
[`country_subdivision`](https://pub.dartlang.org/packages/country_subdivision)
packages of the same [repository](https://github.com/aaassseee/country).

| Package                                                                              | Pub                                                                                                                                   | Use it when                                                                     |
| ------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------- |
| [country](https://pub.dartlang.org/packages/country)                                 | [![pub package](https://img.shields.io/pub/v/country.svg)](https://pub.dartlang.org/packages/country)                                 | You need country data in a Dart or Flutter app                                  |
| [country_subdivision](https://pub.dartlang.org/packages/country_subdivision)         | [![pub package](https://img.shields.io/pub/v/country_subdivision.svg)](https://pub.dartlang.org/packages/country_subdivision)         | You also need ISO 3166-2 subdivisions (states, provinces, ...)                  |
| [flutter_country_utility](https://pub.dartlang.org/packages/flutter_country_utility) | [![pub package](https://img.shields.io/pub/v/flutter_country_utility.svg)](https://pub.dartlang.org/packages/flutter_country_utility) | You are in Flutter and need helpers (localized names, search, phone/postal/geo/VAT) |
| [flutter_country_widget](https://pub.dartlang.org/packages/flutter_country_widget)   | [![pub package](https://img.shields.io/pub/v/flutter_country_widget.svg)](https://pub.dartlang.org/packages/flutter_country_widget)   | You are in Flutter and want ready-made country pickers, form fields, dropdowns, or flags |
| **country_generator** (this package)                                                 | [![pub package](https://img.shields.io/pub/v/country_generator.svg)](https://pub.dartlang.org/packages/country_generator)             | You want to generate the classes yourself (`dev_dependencies` only)             |

## Getting Started

### Install

Add the following lines in your pubspec.yaml file

```yaml
dev_dependencies:
  build_runner: ^latest_version
  country_generator: ^latest_version
```

[![pub package](https://img.shields.io/pub/v/country_generator.svg)](https://pub.dartlang.org/packages/country_generator)

### Configure

Add configuration at the bottom of your pubspec.yaml file, or add nothing to use
the default paths.

- default

```yaml
country_generator:
  generate: country
  sourceFolder: countries
  outputFolder: lib/gen
```

- customize

```yaml
country_generator:
  generate: country
  sourceFolder: your/path/to/countries
  outputFolder: your/output/path
```

- `generate`: which generator to run, `country` (default) or `country_subdivision`
- `sourceFolder`: path to the [countries](https://github.com/countries/countries)
  checkout, which must contain `lib/countries/data`, defaults to `countries`
- `outputFolder`: folder receiving the generated files, defaults to `lib/gen`

### Run

```shell
dart run build_runner build --delete-conflicting-outputs
```

### Output

| `generate`            | Generated files                                                                                            |
| --------------------- | ---------------------------------------------------------------------------------------------------------- |
| `country` (default)   | `country.g.dart` in `outputFolder`, plus one `country/<alpha3>.g.dart` per country                         |
| `country_subdivision` | `country_subdivision.g.dart` in `outputFolder`, plus one `country_subdivision/<alpha3>.g.dart` per country |

The generated files import their sibling classes with relative imports
(`import 'country.dart';`), so they are meant to be generated into the package
which defines `Country` / `CountrySubdivision`. That is how the `country` and
`country_subdivision` packages of this repository are built.

## Maintainer

[Jack Liu](https://github.com/aaassseee)
