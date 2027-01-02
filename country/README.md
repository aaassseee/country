# country

Generated country class with country_generator using countries. This plugin is
using [countries](https://github.com/countries/countries) to generate dart class.

## Which package should I use?

This package only ships the generated country data. Companion packages of the
same [repository](https://github.com/aaassseee/country) build on top of it - add
only the ones you actually need.

| Package                                                                              | Pub                                                                                                                                   | Use it when                                                                     |
| ------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------- |
| **country** (this package)                                                           | [![pub package](https://img.shields.io/pub/v/country.svg)](https://pub.dartlang.org/packages/country)                                 | You need country data in a Dart or Flutter app                                  |
| [country_subdivision](https://pub.dartlang.org/packages/country_subdivision)         | [![pub package](https://img.shields.io/pub/v/country_subdivision.svg)](https://pub.dartlang.org/packages/country_subdivision)         | You also need ISO 3166-2 subdivisions (states, provinces, ...)                  |
| [flutter_country_utility](https://pub.dartlang.org/packages/flutter_country_utility) | [![pub package](https://img.shields.io/pub/v/flutter_country_utility.svg)](https://pub.dartlang.org/packages/flutter_country_utility) | You are in Flutter and need helpers (localized names, search, phone/postal/geo/VAT) |
| [flutter_country_widget](https://pub.dartlang.org/packages/flutter_country_widget)   | [![pub package](https://img.shields.io/pub/v/flutter_country_widget.svg)](https://pub.dartlang.org/packages/flutter_country_widget)   | You are in Flutter and want ready-made country pickers, form fields, dropdowns, or flags |
| [country_generator](https://pub.dartlang.org/packages/country_generator)             | [![pub package](https://img.shields.io/pub/v/country_generator.svg)](https://pub.dartlang.org/packages/country_generator)             | You want to generate these classes yourself (`dev_dependencies` only)           |

## Getting Started

### Install

Add the following lines in your pubspec.yaml file

```yaml
dependencies:
  country: ^latest_version
```

##### latest version

[![pub package](https://img.shields.io/pub/v/country.svg)](https://pub.dartlang.org/packages/country)

### API

#### Which package provides what

- `Country` fields such as `flagEmoji`, and the `Countries` list, ship with this
  package.
- `isoLocalizedShortName`, `isoLocalizedShortNameOrNull` and `Locale.toCountry`
  come from [flutter_country_utility](https://pub.dartlang.org/packages/flutter_country_utility).
- ISO 3166-2 subdivision data comes from
  [country_subdivision](https://pub.dartlang.org/packages/country_subdivision).

#### Short name by locale

Provided by [flutter_country_utility](https://pub.dartlang.org/packages/flutter_country_utility),
which depends on Flutter, so add it instead of, or on top of, `country`.

##### Install

Replace country by installing the following lines in your pubspec.yaml file

```yaml
flutter_country_utility: ^latest_version
```

###### latest version

[![pub package](https://img.shields.io/pub/v/flutter_country_utility.svg)](https://pub.dartlang.org/packages/flutter_country_utility)

e.g

```dart
String getShortNameByLocale(Country country) {
  return country.isoLocalizedShortName(const Locale('zh', 'HK'));
}
```

#### Flag emoji

e.g

```dart
String getCountryFlagEmoji(Country country) {
  return country.flagEmoji;
}
```

#### All country

e.g

```dart
void printAllCountry() {
  for (final country in Countries.values) {
    print(country);
  }
}
```

### Class

#### Country

| Parameter                      | Nullable | Description                                                                                      |
| ------------------------------ | :------: | ------------------------------------------------------------------------------------------------ |
| alpha2                         | &cross;  | two-letter country codes                                                                         |
| alpha3                         | &cross;  | three-letter country codes                                                                       |
| continent                      | &cross;  | country belongs                                                                                  |
| countryCode                    | &cross;  | telephone number prefixes                                                                        |
| currencyCode                   | &cross;  | alpha codes and numeric codes for the representation of currencies                               |
| distanceUnit                   | &cross;  | distance unit                                                                                    |
| gec                            | &check;  | two-letter country codes that were used by the U.S. Government                                   |
| geo                            | &cross;  | GeoData. latitude, longitude and boundary information                                            |
| internationalPrefix            | &check;  | trunk prefix used to select an international telephone circuit for placing an international call |
| ioc                            | &check;  | three-letter abbreviation country codes to refer to each group of athletes                       |
| isoLongName                    | &cross;  | full name                                                                                        |
| isoShortName                   | &cross;  | short name                                                                                       |
| languagesOfficial              | &cross;  | official languages                                                                               |
| languagesSpoken                | &cross;  | spoken languages                                                                                 |
| nationalDestinationCodeLengths | &cross;  | lengths of National Destination Code                                                             |
| nationalNumberLengths          | &cross;  | lengths of phone number                                                                          |
| nationalPrefix                 | &check;  | phone prefix used in this country for dialing national numbers                                   |
| nationality                    | &check;  | identification of a person in international law                                                  |
| number                         | &cross;  | numeric code of country                                                                          |
| postalCode                     | &cross;  | is this country uses postal codes in addresses                                                   |
| postalCodeFormat               | &check;  | regex for valid postal codes                                                                     |
| region                         | &check;  | region this country is in                                                                        |
| startOfWeek                    | &cross;  | starting day of the week                                                                         |
| subregion                      | &check;  | subregion this country is in                                                                     |
| unLocode                       | &cross;  | UN/LOCODE prefix for this country                                                                |
| unMember                       | &cross;  | is a member of the United Nations                                                                |
| unofficialNames                | &cross;  | unofficial, slang names or aliases for this country                                              |
| vehicleRegistrationCode        | &check;  | The vehicle registration code for this Country                                                   |
| worldRegion                    | &cross;  | The World Region this country is in                                                              |
| addressFormat                  | &check;  | template for formatting addresses                                                                |
| vatRates                       | &check;  | value-added tax rate                                                                             |
| nanpPrefix                     | &check;  | North American Numbering Plan area codes                                                         |
| eeaMember                      | &check;  | is a member of the European Economic Area                                                        |
| euMember                       | &check;  | is a member of the European Union                                                                |
| esmMember                      | &check;  | is a member of the European Single Market                                                        |
| euvatMember                    | &check;  | is a member of the European Union VAT area (falls back to `euMember` when unset)                 |
| altCurrency                    | &check;  | complementary currency                                                                           |
| isoShortNameByLanguage         | &cross;  | Map for storing country short name by locale                                                     |

> `country` no longer ships subdivision data by default. If you need ISO-3166-2 subdivision data, use the companion `country_subdivision` package.

#### DistanceUnit(enum class)

| Parameter | Nullable | Description            |
| --------- | :------: | ---------------------- |
| wireName  | &cross;  | Actual value from json |

#### GeoData

| Parameter     | Nullable | Description                               |
| ------------- | :------: | ----------------------------------------- |
| coordinate    | &cross;  | center point of this country              |
| maxCoordinate | &cross;  | the most northeast point of this country  |
| minCoordinate | &cross;  | the most southwest point of this country  |
| boundary      | &cross;  | BoundingBox. bounding box of this country |

#### BoundingBox

| Parameter | Nullable | Description                              |
| --------- | :------: | ---------------------------------------- |
| northeast | &cross;  | the most northeast point of this country |
| southwest | &cross;  | the most southwest point of this country |

#### Coordinate

| Parameter | Nullable | Description                                                                                                   |
| --------- | :------: | ------------------------------------------------------------------------------------------------------------- |
| latitude  | &cross;  | latitude is a geographic coordinate that specifies the north–south position of a point on the Earth's surface |
| longitude | &cross;  | longitude is a geographic coordinate that specifies the east–west position of a point on the Earth's surface  |

#### VatRates

| Parameter    | Nullable | Description        |
| ------------ | :------: | ------------------ |
| standard     | &cross;  | standard rate      |
| reduced      | &cross;  | reduced rates      |
| superReduced | &check;  | super-reduced rate |
| parking      | &check;  | parking rate       |

#### Continent(enum class)

| Parameter | Nullable | Description            |
| --------- | :------: | ---------------------- |
| wireName  | &cross;  | Actual value from json |

#### Region(enum class)

| Parameter | Nullable | Description            |
| --------- | :------: | ---------------------- |
| wireName  | &cross;  | Actual value from json |

#### Week(enum class)

| Parameter | Nullable | Description            |
| --------- | :------: | ---------------------- |
| wireName  | &cross;  | Actual value from json |

#### WorldRegion(enum class)

| Parameter | Nullable | Description            |
| --------- | :------: | ---------------------- |
| wireName  | &cross;  | Actual value from json |

## Maintainer

[Jack Liu](https://github.com/aaassseee)