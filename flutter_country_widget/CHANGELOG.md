## 4.2.0

### Added

- Added `CountryWidgetTheme` (`ThemeExtension`) for app-wide defaults across widgets (favorites, exclusions, flag shape/size/display mode, picker mode, search hint, and custom builders).
- Added searchable `CountryPicker` along with `showCountryPickerBottomSheet` and `showCountryPickerDialog`.
- Added `CountryMultiPicker` along with `showCountryMultiPickerBottomSheet`, `showCountryMultiPickerDialog`, `maxSelections`, and customizable chip/summary/confirm builders.
- Added `CountryPickerFormField` (`FormField<Country>`) with validation, clear support, and custom `pickerLauncher` hooks.
- Added `CountryPhoneNumberField` and `CountryPhoneNumber` with a searchable dial-code picker, programmatic `countryController`, automatic country detection on paste, E.164 output, and optional national length validation.
- Added `CountryPostalCodeField` with automatic `postalCodeFormat` validation, uppercase formatting, and optional hiding when postal codes are not used.
- Added `CountryDropdownMenu`, a Material 3 filterable dropdown backed by a virtualized `OverlayPortal` and `ListView.builder` with keyboard navigation, `itemExtent`, `emptyText`, and `emptyBuilder`.
- Added `CountryFlag` with crisp vector flag rendering via `country_flags` (`CountryFlagDisplayMode.vector` default, plus `emoji`, `emojiWithVectorFallback`, and `alpha2Badge`) and shaped containers (`plain`, `circle`, `roundedRectangle`).
- Added `CountryChip` and `CountryChipList` supporting capped `wrap` layout with an overflow toggle and virtualized `horizontal` layout.
- Expanded `CountryDropdownButton` with `favoriteCountries`, `excludedCountries`, `sortByName`, `showPlusSign`, `flagBuilder`, `flagDisplayMode`, and `CountryWidgetTheme` inheritance.

### Changed

- Added `country_flags` (`>=4.2.0 <5.0.0`) dependency and updated `flutter_country_utility` dependency constraint to `>=6.2.0 <7.0.0`.
- Hardened widget caching, RTL alignment, focus and keyboard handling, disabled states, validation, and circular flag border rendering.

### Docs

- Updated `README.md`, `example/README.md`, and the example app to showcase `CountryWidgetTheme`, pickers, form fields, `CountryDropdownMenu`, and `CountryChipList`.

## 4.1.0

* update dependencies
* exclude build output and platform folders from analysis

## 4.0.0

### Internal

- Dependency updates only in flutter_country_utility

## 3.0.4

* update dependencies

## 3.0.3

* update dependencies

## 3.0.2

* update dependencies

## 3.0.1

* update dependencies

## 3.0.0

* update dependencies
  - added distanceUnit
  - changed nullable with internationalPrefix, nationalPrefix, nationality, region, subregion

## 2.0.1

* update dependencies

## 2.0.0

* update dependencies
  - added unMember and vehicleRegistrationCode

## 1.0.5

* update dependencies

## 1.0.4

* update dependencies

## 1.0.3

* update dependencies

## 1.0.2

* update dependencies

## 1.0.1

* update dependencies

## 1.0.0+1

* updated pubspec topics

## 1.0.0

* added CountryDropdownButton
* initial release
