# country_subdivision

Generated ISO 3166-2 country subdivision classes using data from
[countries](https://github.com/countries/countries).

This package contains subdivision data that was split out of the core
[`country`](https://pub.dartlang.org/packages/country) package so applications can depend
on it only when administrative division data is required.

## Which package should I use?

This package only adds ISO 3166-2 subdivision data and is normally installed
next to [`country`](https://pub.dartlang.org/packages/country).

| Package                                                                              | Pub                                                                                                                                   | Use it when                                                                     |
| ------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------- |
| [country](https://pub.dartlang.org/packages/country)                                 | [![pub package](https://img.shields.io/pub/v/country.svg)](https://pub.dartlang.org/packages/country)                                 | You need country data in a Dart or Flutter app                                  |
| **country_subdivision** (this package)                                               | [![pub package](https://img.shields.io/pub/v/country_subdivision.svg)](https://pub.dartlang.org/packages/country_subdivision)         | You also need ISO 3166-2 subdivisions (states, provinces, ...)                  |
| [flutter_country_utility](https://pub.dartlang.org/packages/flutter_country_utility) | [![pub package](https://img.shields.io/pub/v/flutter_country_utility.svg)](https://pub.dartlang.org/packages/flutter_country_utility) | You are in Flutter and need helpers (localized names, search, phone/postal/geo/VAT) |
| [flutter_country_widget](https://pub.dartlang.org/packages/flutter_country_widget)   | [![pub package](https://img.shields.io/pub/v/flutter_country_widget.svg)](https://pub.dartlang.org/packages/flutter_country_widget)   | You are in Flutter and want ready-made country pickers, form fields, dropdowns, or flags |
| [country_generator](https://pub.dartlang.org/packages/country_generator)             | [![pub package](https://img.shields.io/pub/v/country_generator.svg)](https://pub.dartlang.org/packages/country_generator)             | You want to generate the classes yourself (`dev_dependencies` only)             |

## Install

```yaml
dependencies:
  country_subdivision: ^latest_version
```

[![pub package](https://img.shields.io/pub/v/country_subdivision.svg)](https://pub.dartlang.org/packages/country_subdivision)

## Usage

```dart
import 'package:country_subdivision/country_subdivision.dart';

void main() {
  // All subdivisions of a country, empty when the country code is unknown.
  final usSubdivisions = CountrySubdivisions.byCountry('US');
  print(usSubdivisions.length);

  // A single subdivision by ISO 3166-2 code, throws ArgumentError when unknown.
  final alaska = CountrySubdivisions.byCode('US', 'AK');
  print(alaska.name); // Alaska
  print(alaska.fullCode); // US-AK

  // Same as byCode, but returns null instead of throwing.
  print(CountrySubdivisions.maybeByCode('US', 'ZZ')); // null

  // Every subdivision, or the list of a single country.
  print(CountrySubdivisions.values.length);
  print(CountrySubdivisions.usa.length);
}
```

`CountrySubdivisions.byCountryCode` exposes the same data as a
`Map<String, List<CountrySubdivision>>` keyed by ISO 3166-1 alpha-2 code.

## Generate data locally

This package is generated from the `countries` submodule used by the monorepo,
using [country_generator](https://pub.dartlang.org/packages/country_generator)
with `generate: country_subdivision`.

```shell
dart run build_runner build --delete-conflicting-outputs
```

## Classes

### CountrySubdivision

| Parameter       | Nullable | Description                                      |
| --------------- | :------: | ------------------------------------------------ |
| alpha2          | &cross;  | ISO 3166-1 alpha-2 country code                  |
| alpha3          | &cross;  | ISO 3166-1 alpha-3 country code                  |
| code            | &cross;  | ISO 3166-2 subdivision code without country code |
| fullCode        | &cross;  | ISO 3166-2 subdivision code with country code    |
| name            | &cross;  | Subdivision name                                 |
| unofficialNames | &cross;  | Unofficial, slang names or aliases               |
| geo             | &check;  | Geographic center and bounds                     |
| translations    | &cross;  | Subdivision name by locale                       |
| type            | &check;  | Subdivision type, such as state or province      |
| comments        | &check;  | Additional comments, such as cross references    |

### CountrySubdivisionGeoData

| Parameter     | Nullable | Description                                  |
| ------------- | :------: | -------------------------------------------- |
| coordinate    | &cross;  | Center point of this subdivision             |
| maxCoordinate | &check;  | The most northeast point of this subdivision |
| minCoordinate | &check;  | The most southwest point of this subdivision |

## Maintainer

[Jack Liu](https://github.com/aaassseee)
