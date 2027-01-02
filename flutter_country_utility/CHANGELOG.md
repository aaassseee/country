## 6.2.0

### Added

- Added `CountryUtils` with O(1) lookups (`fromAlpha2`, `fromAlpha3`, `fromNumber`, `fromCode`, `fromFlagEmoji`, `fromCallingCode`, `fromCurrencyCode`, `fromLanguageCode`, `fromName`), NANP-aware `fromPhoneNumber`, flexible `parse`, `deviceCountry`, relevance-ranked `search`, and geographic lookups (`fromCoordinate`, `nearestTo`).
- Added `BuildContextCountryExtension` (`currentLocale`, `currentCountry`, `localizedCountryName`).
- Added `CountryExtension` helpers: `isoLocalizedShortNameOrDefault`, `dialCode`, `normalizedNationalPrefix`, `normalizedInternationalPrefix`, `usesMetric`, `usesImperial`, `primaryLocale`, `officialLocales`, `spokenLocales`, `postalCodeRegExp`, `isValidPostalCode`, `isValidNationalNumberLength`, `formatE164`, `formatAddress`, and `matchesQuery`.
- Added `LocaleExtension.matchesCountry`.
- Added geographic extensions: `CoordinateExtension.distanceTo`, `BoundingBoxExtension` (`contains`, `center`, with antimeridian support), and `CountryGeoExtension` (`distanceTo`, `containsCoordinate`).
- Added VAT extensions: `VatRatesExtension` (`taxAmount`, `grossAmount`, `netFromGross`) and `CountryVatExtension` (`hasVat`, `calculateVat`, `addVat`).
- Added `CountryIterableExtension` for composable sorting (`sortedByName`, `sortedByCallingCode`), prioritization (`prioritize`), exclusion (`exclude`), `search`, filtering (`whereContinent`, `whereRegion`, `whereWorldRegion`, `whereCurrency`, `whereLanguage`, `whereEuMember`, `whereEeaMember`, `whereEuVatMember`, `whereUnMember`, `whereG7Member`, `whereG20Member`), and grouping (`groupByContinent`, `groupByRegion`, `groupByFirstLetter`).

### Changed

- Updated `country` dependency constraint to `>=7.1.1 <8.0.0`.
- Updated `LocaleExtension.toCountry` to use O(1) case-insensitive lookup.
- Optimized `sortedByName` and `sortedByCallingCode` with precomputed sort keys and Unicode-safe `groupByFirstLetter`.
- Improved phone parsing and `formatE164` handling for parenthesized `+` and international prefixes.

### Docs

- Updated `README.md`, `example/README.md`, and the example app to demonstrate search, prioritization, localized names, geo distance, and VAT helpers.

## 6.1.0

* update dependencies
* exclude build output from analysis

## 6.0.0

### Breaking

- Subdivisions were separated into a new package; subdivision-related APIs and code were removed from flutter_country_utility — migration to the new package is required (see commit 351a1be).

### Added

- New subdivision package published (subdivision extraction moved out) (commit 351a1be).

## 5.0.4

* update dependencies

## 5.0.3

* update dependencies

## 5.0.2

* update dependencies

## 5.0.1

* update dependencies

## 5.0.0

* update dependencies
  - added distanceUnit
  - changed nullable with internationalPrefix, nationalPrefix, nationality, region, subregion

## 4.0.1

* update dependencies

## 4.0.0

* update dependencies
    - added unMember and vehicleRegistrationCode

## 3.0.6

* update dependencies

## 3.0.5

* update dependencies

## 3.0.4

* update dependencies

## 3.0.3

* update dependencies

## 3.0.2

* update dependencies

## 3.0.1

* refactor iso name by locale function name

## 3.0.0+2

* update README.md

## 3.0.0+1

* update package topics

## 3.0.0

* upgrade country to '3.0.0'

## 2.0.1

* update dependencies

## 2.0.0

* upgrade country to '2.0.0'
* deprecated longitudeDec

## 1.0.0

* updated country to '1.0.0'

## 0.0.2

* upgrade country to '0.0.4'

## 0.0.1

* initial release
