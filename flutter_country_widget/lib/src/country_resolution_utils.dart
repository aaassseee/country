import 'package:flutter/material.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

import 'country_widget_theme.dart';

/// Captures an immutable snapshot of [Country.alpha2] codes for change
/// detection even when callers mutate a [List<Country>] in place.
List<String> snapshotAlpha2(Iterable<Country>? countries) {
  if (countries == null) return const [];
  return [for (final c in countries) c.alpha2];
}

/// Returns `true` if two [Country.alpha2] snapshots have identical elements in
/// the same order.
bool alpha2ListsEqual(List<String> a, List<String> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Resolves, deduplicates (by [Country.alpha2]), excludes, sorts, and
/// optionally prioritizes a country list.
List<Country> resolveCountryList({
  required Iterable<Country> selectableCountries,
  Iterable<Country>? excludedCountries,
  Iterable<Country>? favoriteCountries,
  required bool sortByName,
  Comparator<Country>? comparator,
  required Locale locale,
  CountryWidgetTheme? countryTheme,
  bool applyFavorites = true,
}) {
  final effectiveExcluded =
      excludedCountries ?? countryTheme?.excludedCountries ?? const [];
  final effectiveFavorites =
      favoriteCountries ?? countryTheme?.favoriteCountries ?? const [];
  final effectiveComparator = comparator ?? countryTheme?.comparator;

  final excludedAlpha2 = {for (final c in effectiveExcluded) c.alpha2};
  final seenAlpha2 = <String>{};
  var list = <Country>[
    for (final country in selectableCountries)
      if (!excludedAlpha2.contains(country.alpha2) &&
          seenAlpha2.add(country.alpha2))
        country,
  ];

  if (effectiveComparator != null) {
    list.sort(effectiveComparator);
  } else if (sortByName) {
    list = list.sortedByName(locale);
  }

  if (applyFavorites && effectiveFavorites.isNotEmpty) {
    list = list.prioritize(effectiveFavorites);
  }

  return list;
}

/// Merges widget-level and theme-level search [InputDecoration] while ensuring
/// explicit [widgetHintText] takes precedence over theme `searchDecoration.hintText`.
InputDecoration buildCountrySearchDecoration({
  required InputDecoration? widgetDecoration,
  required InputDecoration? themeDecoration,
  required String? widgetHintText,
  required String fallbackHintText,
  required String query,
  required String clearTooltip,
  required VoidCallback onClear,
}) {
  final baseDecoration = widgetDecoration ??
      themeDecoration ??
      const InputDecoration(
        prefixIcon: Icon(Icons.search),
        border: OutlineInputBorder(),
        isDense: true,
      );

  final effectiveHint = widgetDecoration?.hintText ??
      widgetHintText ??
      themeDecoration?.hintText ??
      fallbackHintText;

  final effectiveSuffix = (widgetDecoration ?? themeDecoration)?.suffixIcon ??
      (query.isEmpty
          ? null
          : IconButton(
              icon: const Icon(Icons.clear),
              tooltip: clearTooltip,
              onPressed: onClear,
            ));

  if (baseDecoration.hint != null) {
    return baseDecoration.copyWith(suffixIcon: effectiveSuffix);
  }

  return baseDecoration.copyWith(
    hintText: effectiveHint,
    suffixIcon: effectiveSuffix,
  );
}

/// Builds an empty search state that keeps [scrollController] attached when
/// used inside a [DraggableScrollableSheet].
Widget buildCountryPickerEmptyState({
  required BuildContext context,
  required String emptyText,
  WidgetBuilder? emptyBuilder,
  ScrollController? scrollController,
  bool shrinkWrap = false,
}) {
  final theme = Theme.of(context);
  final content = emptyBuilder?.call(context) ??
      Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            emptyText,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );

  if (!shrinkWrap && scrollController != null) {
    return CustomScrollView(
      controller: scrollController,
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: content,
        ),
      ],
    );
  }

  return content;
}
