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
}
