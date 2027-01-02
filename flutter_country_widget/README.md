# flutter_country_widget

Flutter pre-defined, highly customizable widgets for [country](https://pub.dartlang.org/packages/country),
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
| [flutter_country_utility](https://pub.dartlang.org/packages/flutter_country_utility) | [![pub package](https://img.shields.io/pub/v/flutter_country_utility.svg)](https://pub.dartlang.org/packages/flutter_country_utility) | You are in Flutter and need helpers (localized names, search, phone/postal/geo/VAT) |
| **flutter_country_widget** (this package)                                            | [![pub package](https://img.shields.io/pub/v/flutter_country_widget.svg)](https://pub.dartlang.org/packages/flutter_country_widget)   | You are in Flutter and want ready-made country pickers, form fields, dropdowns, or flags |
| [country_generator](https://pub.dartlang.org/packages/country_generator)             | [![pub package](https://img.shields.io/pub/v/country_generator.svg)](https://pub.dartlang.org/packages/country_generator)             | You want to generate the classes yourself (`dev_dependencies` only)             |

## Getting Started

### Install

Add the following lines in your pubspec.yaml file

```yaml
dependencies:
  flutter_country_widget: ^latest_version
```

[![pub package](https://img.shields.io/pub/v/flutter_country_widget.svg)](https://pub.dartlang.org/packages/flutter_country_widget)

## App-Wide Customization (`CountryWidgetTheme`)

Configure defaults once in `ThemeData.extensions` and every widget in
`flutter_country_widget` inherits them automatically, while still allowing
per-widget overrides:

```dart
MaterialApp(
  theme: ThemeData(
    useMaterial3: true,
    extensions: [
      CountryWidgetTheme(
        favoriteCountries: const [Countries.usa, Countries.gbr, Countries.hkg],
        excludedCountries: const [Countries.ata],
        flagShape: CountryFlagShape.roundedRectangle,
        flagDisplayMode: CountryFlagDisplayMode.vector,
        pickerMode: CountryPickerMode.bottomSheet,
        searchHintText: 'Find a country...',
        // Optional: plug in SVG or custom asset flags globally
        // flagBuilder: (context, country) => MySvgFlag(country.alpha2),
      ),
    ],
  ),
)
```

## Widgets

### Searchable Country Picker (Bottom Sheet, Dialog, or Embedded)

Customize as little or as much as you want with `flagBuilder`, `titleBuilder`,
`subtitleBuilder`, `trailingBuilder`, `itemBuilder`, `searchFieldBuilder`,
`sectionHeaderBuilder`, `separatorBuilder`, `emptyBuilder`, `header`, `footer`,
`filterMatcher`, and `comparator`.

```dart
final Country? picked = await showCountryPickerBottomSheet(
  context: context,
  title: 'Select country',
  favoriteCountries: const [Countries.usa, Countries.gbr, Countries.hkg],
  showCallingCode: true,
  subtitleBuilder: (context, country) => Text(country.currencyCode),
);

final Country? pickedFromDialog = await showCountryPickerDialog(
  context: context,
  favoriteCountries: const [Countries.usa, Countries.jpn],
);
```

### Multi-Select Country Picker

Supports `maxSelections`, `chipBuilder`, `selectionSummaryBuilder`,
`itemBuilder`, `confirmButtonBuilder`, and bottom-sheet/dialog helpers.

```dart
final List<Country>? shippingZones = await showCountryMultiPickerBottomSheet(
  context: context,
  title: 'Shipping destinations',
  initialSelectedCountries: selected,
  maxSelections: 10,
);
```

### CountryPickerFormField

Drop-in `FormField<Country>` with `validator`, `onSaved`, `allowClear`,
`placeholderBuilder`, `selectedBuilder`, and custom `pickerLauncher` hook.

```dart
CountryPickerFormField(
  decoration: const InputDecoration(labelText: 'Country'),
  favoriteCountries: const [Countries.usa, Countries.gbr, Countries.hkg],
  allowClear: true,
  validator: (value) => value == null ? 'Please select a country' : null,
  onChanged: (country) {},
)
```

### CountryPhoneNumberField

International phone input with a searchable dial-code selector, optional
programmatic `countryController` (`ValueNotifier<Country>`), custom
`prefixBuilder` / `pickerLauncher`, automatic country detection when pasting
`+`-prefixed numbers, E.164 output, and optional national length validation.

```dart
final phoneCountry = ValueNotifier<Country>(Countries.usa);

CountryPhoneNumberField(
  countryController: phoneCountry,
  validateLength: true,
  onChanged: (CountryPhoneNumber phone) {
    debugPrint('${phone.e164} (valid: ${phone.isValidLength})');
  },
)
```

### CountryPostalCodeField

Validates postal/ZIP codes automatically against `country.postalCodeFormat`,
auto-uppercases alphanumeric codes, supports custom `optionalHelperTextBuilder`,
and hides or marks optional for countries without postal codes.

```dart
CountryPostalCodeField(
  country: selectedCountry,
  hideWhenNotRequired: false,
  onChanged: (postalCode) {},
)
```

### CountryDropdownMenu (Material 3)

Filterable Material 3 country dropdown backed by a virtualized `OverlayPortal`
and `ListView.builder` with keyboard navigation, favorite prioritization,
`itemExtent`, `emptyText`, `emptyBuilder`, custom `entryBuilder`,
`labelBuilder`, `flagBuilder`, `filterMatcher`, and `comparator`.

```dart
CountryDropdownMenu(
  label: const Text('Country'),
  favoriteCountries: const [Countries.usa, Countries.hkg, Countries.jpn],
  onSelected: (country) {},
)
```

### CountryFlag, CountryChip & CountryChipList

`CountryFlag` renders crisp, full-color binary-SVG vector flags across **Web,
Windows, macOS, Linux, Android, and iOS** by default
(`CountryFlagDisplayMode.vector`), with accessible screen-reader labels,
shaped containers (`plain`, `circle`, `roundedRectangle`), optional
`displayMode` (`vector`, `emoji`, `emojiWithVectorFallback`, `alpha2Badge`),
and a custom `builder` hook. `CountryChip` adapts between `Chip`, `ActionChip`,
`FilterChip`, and `InputChip`.

When displaying large selections (up to all 249 countries), use
`CountryChipList`:
- `CountryChipListLayout.wrap` (default) caps rendered chips to
  `maxVisibleChips` (default `12`) with an interactive `+N more` / `Show less`
  toggle so adding or removing chips stays fast.
- `CountryChipListLayout.horizontal` renders a lazily virtualized horizontal
  `ListView` with O(1) build cost.

```dart
const CountryFlag(
  country: Countries.jpn,
  size: 28,
  shape: CountryFlagShape.circle,
);

CountryChip(
  country: Countries.hkg,
  labelType: CountryChipLabelType.currency,
  onDeleted: () {},
);

CountryChipList(
  countries: selectedCountries,
  layout: CountryChipListLayout.wrap,
  maxVisibleChips: 12,
  onDeleted: (country) {},
);
```

### CountryDropdownButton & CountryDropdownButton.predefined

Pre-defined layouts are selected with `CountryDropDownButtonType`: `name`,
`callingCode` or `currency`, with optional `favoriteCountries`,
`excludedCountries`, `sortByName`, `showPlusSign`, `flagDisplayMode`, and
`flagBuilder`.

```dart
CountryDropdownButton.predefined(
  type: CountryDropDownButtonType.name,
  onChanged: (value) {},
  hint: const Text('Please select a country'),
)
```

## Maintainer

[Jack Liu](https://github.com/aaassseee)
