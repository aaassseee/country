import 'dart:ui';

import 'package:country/country.dart';

import 'country_utils.dart';
import 'extension.dart';

/// Composable filtering, sorting, prioritization, search, and grouping helpers
/// for `Iterable<Country>`.
extension CountryIterableExtension on Iterable<Country> {
  /// Returns a new list sorted alphabetically by localized short name for
  /// [locale] (case-insensitive, falling back to [Country.isoShortName]),
  /// breaking ties by [Country.alpha2].
  List<Country> sortedByName([Locale? locale]) {
    final list = toList();
    final sortKeys = <String, String>{
      for (final country in list)
        country.alpha2:
            country.isoLocalizedShortNameOrDefault(locale).toLowerCase(),
    };
    list.sort((a, b) {
      final cmp = sortKeys[a.alpha2]!.compareTo(sortKeys[b.alpha2]!);
      return cmp != 0 ? cmp : a.alpha2.compareTo(b.alpha2);
    });
    return list;
  }

  /// Returns a new list sorted numerically by [Country.countryCode] (calling
  /// code), breaking ties by [Country.alpha2].
  List<Country> sortedByCallingCode() {
    final list = toList();
    final codeKeys = <String, int>{
      for (final country in list)
        country.alpha2: int.tryParse(country.countryCode) ?? 0,
    };
    list.sort((a, b) {
      final cmp = codeKeys[a.alpha2]!.compareTo(codeKeys[b.alpha2]!);
      return cmp != 0 ? cmp : a.alpha2.compareTo(b.alpha2);
    });
    return list;
  }

  /// Places [favorites] at the beginning of the returned list (preserving their
  /// order and only including those present in `this`), followed by the
  /// remaining countries without duplicates.
  List<Country> prioritize(Iterable<Country> favorites) {
    final source = toList(growable: false);
    final byAlpha2 = <String, Country>{};
    for (final country in source) {
      byAlpha2.putIfAbsent(country.alpha2, () => country);
    }

    final prioritizedAlpha2 = <String>{};
    final result = <Country>[];

    for (final fav in favorites) {
      final existing = byAlpha2[fav.alpha2];
      if (existing != null && prioritizedAlpha2.add(fav.alpha2)) {
        result.add(existing);
      }
    }

    for (final country in source) {
      if (prioritizedAlpha2.add(country.alpha2)) {
        result.add(country);
      }
    }

    return result;
  }

  /// Returns a list excluding any country present in [excluded] (matched by
  /// [Country.alpha2]).
  List<Country> exclude(Iterable<Country> excluded) {
    final excludedAlpha2 = {for (final c in excluded) c.alpha2};
    if (excludedAlpha2.isEmpty) {
      return toList();
    }
    return [
      for (final country in this)
        if (!excludedAlpha2.contains(country.alpha2)) country,
    ];
  }

  /// Relevance-ranked search over this iterable using [CountryUtils.search].
  List<Country> search(String query, {Locale? locale}) {
    return CountryUtils.search(query, countries: this, locale: locale);
  }

  /// Filters countries belonging to [continent].
  List<Country> whereContinent(Continent continent) =>
      where((c) => c.continent == continent).toList();

  /// Filters countries belonging to [region].
  List<Country> whereRegion(Region region) =>
      where((c) => c.region == region).toList();

  /// Filters countries belonging to [worldRegion].
  List<Country> whereWorldRegion(WorldRegion worldRegion) =>
      where((c) => c.worldRegion == worldRegion).toList();

  /// Filters countries using [currencyCode] (case-insensitive).
  List<Country> whereCurrency(
    String currencyCode, {
    bool includeAltCurrency = false,
  }) {
    final normalized = currencyCode.trim().toUpperCase();
    return where(
      (c) =>
          c.currencyCode.toUpperCase() == normalized ||
          (includeAltCurrency && c.altCurrency?.toUpperCase() == normalized),
    ).toList();
  }

  /// Filters countries where [languageCode] is official (or spoken when
  /// [officialOnly] is `false`).
  List<Country> whereLanguage(
    String languageCode, {
    bool officialOnly = true,
  }) {
    final normalized = languageCode.trim().toLowerCase();
    return where(
      (c) =>
          c.languagesOfficial.any((l) => l.toLowerCase() == normalized) ||
          (!officialOnly &&
              c.languagesSpoken.any((l) => l.toLowerCase() == normalized)),
    ).toList();
  }

  /// Filters countries that are members of the European Union.
  List<Country> whereEuMember() => where((c) => c.euMember).toList();

  /// Filters countries that are members of the European Economic Area.
  List<Country> whereEeaMember() => where((c) => c.eeaMember).toList();

  /// Filters countries that participate in the EU VAT area.
  List<Country> whereEuVatMember() => where((c) => c.euvatMember).toList();

  /// Filters countries that are members of the United Nations.
  List<Country> whereUnMember() => where((c) => c.unMember).toList();

  /// Filters countries that are members of the Group of Seven (G7).
  List<Country> whereG7Member() => where((c) => c.g7Member).toList();

  /// Filters countries that are members of the Group of Twenty (G20).
  List<Country> whereG20Member() => where((c) => c.g20Member).toList();

  /// Groups countries by [Country.continent].
  Map<Continent, List<Country>> groupByContinent() {
    final result = <Continent, List<Country>>{};
    for (final country in this) {
      result.putIfAbsent(country.continent, () => <Country>[]).add(country);
    }
    return result;
  }

  /// Groups countries by [Country.region], skipping countries with a `null`
  /// region.
  Map<Region, List<Country>> groupByRegion() {
    final result = <Region, List<Country>>{};
    for (final country in this) {
      final region = country.region;
      if (region != null) {
        result.putIfAbsent(region, () => <Country>[]).add(country);
      }
    }
    return result;
  }

  /// Groups countries by the uppercased first character of their localized
  /// short name for [locale] (useful for alphabetical section headers).
  Map<String, List<Country>> groupByFirstLetter([Locale? locale]) {
    final sorted = sortedByName(locale);
    final result = <String, List<Country>>{};
    for (final country in sorted) {
      final name = country.isoLocalizedShortNameOrDefault(locale).trim();
      final key = name.isEmpty
          ? '#'
          : String.fromCharCode(name.runes.first).toUpperCase();
      result.putIfAbsent(key, () => <Country>[]).add(country);
    }
    return result;
  }
}
