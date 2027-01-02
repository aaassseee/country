# flutter_country_utility_example

Demonstrates how to use
[flutter_country_utility](https://pub.dartlang.org/packages/flutter_country_utility).

Run it with `flutter run`. The page demonstrates localized country names via
`context.localizedCountryName`, prioritized and searchable country lists
(`sortedByName`, `prioritize`, `search`), dial code and currency display,
metric/VAT helpers (`usesMetric`, `hasVat`), and great-circle distance
(`distanceTo`). That is the only package this example depends on, since
`flutter_country_utility` re-exports `country`.
