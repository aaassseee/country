import 'dart:ui';

import 'package:country/country.dart';
import 'package:flutter/widgets.dart';

import 'extension.dart';

/// Convenience [BuildContext] helpers for resolving the active locale's country
/// and localized country names.
extension BuildContextCountryExtension on BuildContext {
  /// Active [Locale] from [Localizations.maybeLocaleOf], falling back to
  /// [PlatformDispatcher.instance.locale].
  Locale get currentLocale =>
      Localizations.maybeLocaleOf(this) ?? PlatformDispatcher.instance.locale;

  /// Resolves the [Country] corresponding to [currentLocale], or `null` when
  /// the locale has no matching country code.
  Country? get currentCountry => currentLocale.toCountry;

  /// Returns the localized short name of [country] using [currentLocale],
  /// safely falling back to [Country.isoShortName].
  String localizedCountryName(Country country) =>
      country.isoLocalizedShortNameOrDefault(currentLocale);
}
