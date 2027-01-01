import 'package:country/country.dart';
import 'package:test/test.dart';

void main() {
  test('flag emoji', () {
    expect(Countries.hkg.flagEmoji, '🇭🇰');
  });

  test('equal', () {
    expect(Countries.hkg == Countries.hkg, true);
    expect(Countries.hkg == Countries.twn, false);
  });

  test('EUVAT membership', () {
    // Monaco has an explicit `euvat_member: true` flag without being an EU
    // member.
    expect(Countries.mco.euMember, false);
    expect(Countries.mco.euvatMember, true);

    // Guadeloupe has an explicit `euvat_member: false` flag while being an EU
    // member.
    expect(Countries.glp.euMember, true);
    expect(Countries.glp.euvatMember, false);

    // Countries without an `euvat_member` flag fall back to `euMember`.
    expect(Countries.deu.euMember, true);
    expect(Countries.deu.euvatMember, true);
    expect(Countries.aus.euMember, false);
    expect(Countries.aus.euvatMember, false);
  });

  test('parses integer and decimal VAT rates from json', () {
    final rates = VatRates.fromJson({
      'standard': 7.5,
      'reduced': [10, 13.5],
      'super_reduced': 4.9,
      'parking': 13,
    });

    expect(rates.standard, 7.5);
    expect(rates.reduced, [10.0, 13.5]);
    expect(rates.superReduced, 4.9);
    expect(rates.parking, 13.0);

    final minimal = VatRates.fromJson({
      'standard': 20,
      'reduced': [],
      'super_reduced': null,
      'parking': null,
    });

    expect(minimal.standard, 20.0);
    expect(minimal.reduced, isEmpty);
    expect(minimal.superReduced, isNull);
    expect(minimal.parking, isNull);
  });

  test('generated countries have unique ISO codes', () {
    expect(Countries.values, isNotEmpty);

    final alpha2Codes = <String>{};
    final alpha3Codes = <String>{};
    for (final country in Countries.values) {
      expect(alpha2Codes.add(country.alpha2), isTrue,
          reason: 'Duplicate alpha2 code: ${country.alpha2}');
      expect(alpha3Codes.add(country.alpha3), isTrue,
          reason: 'Duplicate alpha3 code: ${country.alpha3}');
    }
  });
}
