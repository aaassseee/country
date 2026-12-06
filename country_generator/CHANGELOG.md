## 7.1.0

### Added

* generate `euvatMember` for country object, falling back to `eu_member` when `euvat_member` is missing
* generate `comments` for subdivision object

### Fix

* keep subdivision geo data when only one of `latitude` or `longitude` is available instead of dropping it

## 7.0.0

### Breaking

* seperate subdivision into another package (commit 351a1be, 2026-05-17) — update imports and add the new subdivision package as a dependency if your code relied on subdivision generation inside country_generator.

### Added

* add alpha2 and alpha3 to subdivision object (commit 6227065, 2026-05-25)

### Internal

* remove circular dependency between country and country_generator (commit a179c40, 2026-05-17)

## 6.0.4

* update dependencies

## 6.0.3

* update dependencies

## 6.0.2

* added support for isoShortNameLowerCase field

## 6.0.1

* update dependencies
* updated generated country with new data

## 6.0.0

* upgraded dependencies
* updated generator with new structure
    - added distanceUnit
    - changed nullable with internationalPrefix, nationalPrefix, nationality, region, subregion

## 5.0.1

* sort generated data alphabetically
* upgraded dependencies

## 5.0.0

* added unMember and vehicleRegistrationCode
* upgraded dependencies

## 4.1.6

* upgraded dependencies

## 4.1.5

* upgraded dependencies

## 4.1.4

* upgraded dependencies

## 4.1.3

* upgraded dependencies

## 4.1.2

* upgraded dependencies

## 4.1.1

* changed generated country to static const for exposing to function default value

## 4.1.0

* generate country data into multiple files

## 4.0.1

* added g7Member and g20Member
* changed generated code from part of to import

## 4.0.0

* support subdivision generation
* upgraded country to '4.0.0'
* read countries data from data folder instead of cache folder

## 3.0.0

* upgraded country to '3.0.0'
* read countries data from data folder instead of cache folder

## 2.0.1

* update dependencies

## 2.0.0

* upgraded country to '2.0.0'
* deprecated longitudeDec

## 1.0.0

* upgraded country to '1.0.0'
* added Week class to string extension

## 0.0.4

* upgraded country to '0.0.4'

## 0.0.3

* added documentation

## 0.0.2

* fixed generated class with error

## 0.0.1

* initial release
