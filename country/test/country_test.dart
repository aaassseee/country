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

  test('includes updated country data from submodule', () {
    expect(Countries.are.nationality, 'Emirati');
    expect(Countries.tls.currencyCode, 'USD');
    expect(Countries.tls.languagesOfficial, containsAll(['pt', 'tet']));
    expect(Countries.kor.nationalDestinationCodeLengths, [1, 2]);
    expect(Countries.kor.nationalNumberLengths, [8, 9, 10]);
    expect(Countries.kor.startOfWeek, Week.sunday);
    expect(Countries.aut.vatRates?.reduced, [10, 13]);
    expect(Countries.aut.vatRates?.superReduced, 4.9);
    expect(Countries.aut.vatRates?.parking, 13);
  });
}
