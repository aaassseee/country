# flutter_country_utility_example

Demonstrates how to use
[flutter_country_utility](https://pub.dartlang.org/packages/flutter_country_utility).

Run it with `flutter run`. The page shows a country dropdown built with
`DropdownButtonFormField`; every entry is rendered with
`isoLocalizedShortName` for the current locale, and the flag emoji of the
selected country is displayed below it. That is the only package this example
depends on, since `flutter_country_utility` re-exports `country`.
