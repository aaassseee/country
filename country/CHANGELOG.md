## 7.1.1

### Data

- Updated generated country data and bumped the `countries` submodule (`9da8d36` to `5898d82`).

### Docs

- Clarified package selection and usage in `README.md` and `example/README.md`.

### Internal

- Added tests covering integer and decimal `VatRates.fromJson` parsing and unique ISO alpha-2/alpha-3 codes across `Countries.values`.

## 7.1.0

### Added

- Added `euvatMember`, reporting whether a country participates in the European Union VAT area. Countries without an explicit `euvat_member` flag fall back to `euMember`.

### Data

- Updated generated country data and bumped the countries submodule.

### Internal

- Added tests covering EU VAT membership.
- Enabled commit message spell checking and ignored JetBrains IDE project files.

## 7.0.0

### Breaking

- Separated `subdivision` into a separate package — may require updating imports and package references for code that previously accessed subdivisions directly from `country`.
- Removed circular dependency between `country` and `country_generator` — adjust any code that imported both packages.

### Internal

- Reverted local dependency overrides and applied dependency bumps and housekeeping.
- Changelog and run configuration updates.

### Fix

- Fixed a null crash when parsing `unofficial_names`.

### Data

- Updated generated country data and bumped the countries submodule.

## 6.0.4

* update dependencies
* updated generated country with new data

## 6.0.3

* added isoShortNameLowerCase field

## 6.0.2

* update dependencies
* updated generated country with new data

## 6.0.1

* update dependencies
* updated generated country with new data

## 6.0.0

* update dependencies
* updated generated country with new data
* updated generated country with new structure
    - added distanceUnit
    - changed nullable with internationalPrefix, nationalPrefix, nationality, region, subregion

## 5.0.1

* update dependencies
* updated generated country with new data

## 5.0.0

* added unMember and vehicleRegistrationCode
* updated generated country with new data

## 4.1.10

* updated generated country with new data

# 4.1.9

* updated generated country with new data

## 4.1.8

* updated generated country with new data

## 4.1.7

* updated generated country with new data

## 4.1.6

* updated generated country with new data

## 4.1.5

* updated generated country with new data

## 4.1.4

* updated generated country with new data

## 4.1.3

* updated generated country with new data

## 4.1.2

* updated generated country with new data

## 4.1.1

* updated generated country to static const

## 4.1.0+1

* updated README.md

## 4.1.0

* breakdown generated country data into multiple files

## 4.0.3

* updated generated country with new data

## 4.0.2

* updated generated country with new data

## 4.0.1

* changed eeaMember euMember esmMember should not be nullable boolean
* added g7Member and g20Member
* updated generated country file

## 4.0.0

* added subdivision to country object
* updated submodule
* updated generated country with new data

## 3.0.1+1

* update package topics

## 3.0.1

* fix dart sdk constraint

## 3.0.0

* changed all class from positioned parameter to named parameter
* renamed parameter isoShortNameByLanguage to isoShortNameByLocale

## 2.0.9

* updated submodule
* updated generated country with new data

## 2.0.8

* updated submodule
* updated generated country with new data

## 2.0.7

* updated submodule
* updated generated country with new data

## 2.0.6

* updated submodule
* updated generated country with new data

## 2.0.5

* updated submodule
* updated generated country with new data

## 2.0.4

* updated submodule
* updated generated country with new data

## 2.0.3

* update dependencies
* updated submodule
* updated generated country with new data

## 2.0.2

* updated submodule
* updated generated country with new data

## 2.0.1

* updated submodule
* updated generated country with new data

## 2.0.0

* upgrade country to '2.0.0'
* deprecated longitudeDec

## 1.0.1

* updated submodule with new data

## 1.0.0+1

* fixed README.md typo

## 1.0.0

* (Breaking change) changed start of week from string to week enum class
* updated submodule with new data

## 0.0.4+1

* updated README.md

## 0.0.4

* removed flutter as dependency

## 0.0.3

* added documentation
* separated iso short name by locale method
  to [flutter_country](https://github.com/aaassseee/country/tree/master/flutter_country)

## 0.0.2

* added flag emoji
* added iso short name by locale method

## 0.0.1

* initial release
