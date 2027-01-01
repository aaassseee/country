import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CountryExtension', () {
    test('short name by locale', () {
      expect(
          Countries.hkg.isoLocalizedShortName(const Locale('zh', 'HK')), '香港');
      expect(Countries.hkg.isoLocalizedShortName(const Locale('en', 'US')),
          'Hong Kong');
      expect(
          Countries.gbr.isoLocalizedShortName(const Locale.fromSubtags(
              languageCode: 'zh', scriptCode: 'Hant', countryCode: 'HK')),
          '英國');

      expect(
        Countries.gbr.isoLocalizedShortName(),
        Countries.gbr.isoLocalizedShortName(PlatformDispatcher.instance.locale),
      );

      expect(() => Countries.hkg.isoLocalizedShortName(const Locale('ZH', 'hk')),
          throwsArgumentError);
      expect(() => Countries.hkg.isoLocalizedShortName(const Locale('En', 'US')),
          throwsArgumentError);
    });

    test('isoLocalizedShortNameOrDefault never throws and falls back', () {
      expect(
        Countries.hkg.isoLocalizedShortNameOrDefault(const Locale('zh', 'HK')),
        '香港',
      );
      expect(
        Countries.hkg.isoLocalizedShortNameOrDefault(const Locale('zz', 'ZZ')),
        Countries.hkg.isoShortName,
      );
    });

    test('dialCode, prefixes, units, and locales', () {
      expect(Countries.usa.dialCode, '+1');
      expect(Countries.hkg.dialCode, '+852');

      expect(Countries.gbr.normalizedNationalPrefix, '0');
      expect(Countries.hkg.normalizedNationalPrefix, isNull);
      expect(Countries.ala.normalizedNationalPrefix, isNull);

      expect(Countries.usa.normalizedInternationalPrefix, '011');
      expect(Countries.deu.normalizedInternationalPrefix, '00');
      expect(Countries.ala.normalizedInternationalPrefix, isNull);

      expect(Countries.usa.usesImperial, isTrue);
      expect(Countries.usa.usesMetric, isFalse);
      expect(Countries.deu.usesMetric, isTrue);
      expect(Countries.deu.usesImperial, isFalse);

      expect(Countries.usa.primaryLocale, const Locale('en', 'US'));
      expect(Countries.can.officialLocales,
          const [Locale('en', 'CA'), Locale('fr', 'CA')]);
      expect(Countries.hkg.spokenLocales,
          const [Locale('en', 'HK'), Locale('zh', 'HK')]);
    });

    test('postalCodeRegExp and isValidPostalCode', () {
      expect(Countries.usa.postalCodeRegExp(), isNotNull);
      expect(Countries.usa.isValidPostalCode('94107'), isTrue);
      expect(Countries.usa.isValidPostalCode('94107-1234'), isTrue);
      expect(Countries.usa.isValidPostalCode('9410'), isFalse);
      expect(Countries.usa.isValidPostalCode('941070'), isFalse);
      expect(Countries.usa.isValidPostalCode(''), isFalse);

      expect(Countries.gbr.isValidPostalCode('SW1A 1AA'), isTrue);
      expect(Countries.gbr.isValidPostalCode('sw1a 1aa'), isTrue);
      expect(Countries.gbr.isValidPostalCode('sw1a 1aa', caseSensitive: true),
          isFalse);
      expect(Countries.can.isValidPostalCode('K1A 0B1'), isTrue);

      // Hong Kong has postalCode == false
      expect(Countries.hkg.postalCodeRegExp(), isNull);
      expect(Countries.hkg.isValidPostalCode(''), isTrue);
      expect(Countries.hkg.isValidPostalCode('   '), isTrue);
      expect(Countries.hkg.isValidPostalCode('12345'), isFalse);
    });

    test('isValidNationalNumberLength and formatE164', () {
      expect(Countries.hkg.isValidNationalNumberLength('9123 4567'), isTrue);
      expect(Countries.hkg.isValidNationalNumberLength('+852 9123-4567'), isTrue);
      expect(Countries.hkg.isValidNationalNumberLength('912345'), isFalse);
      expect(Countries.hkg.isValidNationalNumberLength(''), isFalse);

      expect(Countries.usa.isValidNationalNumberLength('(415) 555-0123'), isTrue);
      expect(Countries.usa.isValidNationalNumberLength('1-415-555-0123'), isTrue);
      expect(Countries.usa.isValidNationalNumberLength('+1 415 555 0123'), isTrue);
      expect(Countries.usa.isValidNationalNumberLength('555-0123'), isFalse);

      expect(Countries.hkg.formatE164('9123 4567'), '+85291234567');
      expect(Countries.hkg.formatE164('+852 9123 4567'), '+85291234567');
      expect(Countries.gbr.formatE164('07911 123456'), '+447911123456');
      expect(Countries.gbr.formatE164('0044 7911 123456'), '+447911123456');
      expect(Countries.gbr.formatE164('0044'), isNull);
      expect(Countries.gbr.formatE164('+44 0'), isNull);
      expect(Countries.gbr.formatE164('+44 (0) 7911 123456'), '+447911123456');
      expect(Countries.gbr.isValidNationalNumberLength('+44 (0) 7911 123456'),
          isTrue);
      // Countries with non-0 trunk prefix & consecutive lengths must keep valid E.164 digits
      expect(Countries.ukr.formatE164('+380 800 500 123'), '+380800500123');
      expect(Countries.ukr.formatE164('810 380 800 500 123'), '+380800500123');
      expect(Countries.lbr.formatE164('+231 22 123 456'), '+23122123456');
      expect(Countries.hkg.formatE164('(+852) 9123 4567'), '+85291234567');
      expect(
        Countries.hkg.isValidNationalNumberLength('(+852) 9123 4567'),
        isTrue,
      );
      expect(Countries.deu.formatE164('030 12345678'), '+493012345678');
      expect(Countries.usa.formatE164('1 (415) 555-0123'), '+14155550123');
      expect(Countries.usa.formatE164('(415) 555-0123'), '+14155550123');
      expect(Countries.usa.formatE164('+44 7911 123456'), isNull);
      expect(Countries.usa.isValidNationalNumberLength('+852 1234567'), isFalse);
      expect(Countries.usa.formatE164('   '), isNull);
    });

    test('formatAddress formats template and collapses blanks', () {
      final usAddress = Countries.usa.formatAddress(
        recipient: 'Jane Doe',
        street: '1600 Amphitheatre Pkwy',
        city: 'Mountain View',
        regionShort: 'CA',
        postalCode: '94043',
        locale: const Locale('en', 'US'),
      );
      expect(
        usAddress,
        'Jane Doe\n1600 Amphitheatre Pkwy\nMountain View CA 94043\nUnited States',
      );

      final deAddress = Countries.deu.formatAddress(
        street: 'Unter den Linden 1',
        city: 'Berlin',
        postalCode: '10117',
        includeCountry: false,
      );
      expect(deAddress, 'Unter den Linden 1\n10117 Berlin');

      // Japanese template drops '〒{{postalcode}}' line when postalCode is omitted
      final jpNoPostal = Countries.jpn.formatAddress(
        city: 'Shibuya',
        includeCountry: false,
      );
      expect(jpNoPostal, 'Shibuya');

      // Single-pass replacement prevents token injection from user values
      final injected = Countries.usa.formatAddress(
        recipient: '{{city}}',
        city: 'Boston',
        includeCountry: false,
      );
      expect(injected, '{{city}}\nBoston');

      // Symmetric fallback: regionShort fills {{region}} on fallback/non-short templates
      final hkAddress = Countries.hkg.formatAddress(
        city: 'Kowloon',
        regionShort: 'KLN',
        includeCountry: false,
      );
      expect(hkAddress, 'Kowloon KLN');

      // Whitespace-only regionShort does not shadow region
      final usWhitespaceRegionShort = Countries.usa.formatAddress(
        city: 'Austin',
        region: 'Texas',
        regionShort: '   ',
        includeCountry: false,
      );
      expect(usWhitespaceRegionShort, 'Austin Texas');
    });

    test('matchesQuery matches codes, names, calling code, currency, emoji', () {
      expect(Countries.jpn.matchesQuery('jp'), isTrue);
      expect(Countries.jpn.matchesQuery('JPN'), isTrue);
      expect(Countries.jpn.matchesQuery('81'), isTrue);
      expect(Countries.jpn.matchesQuery('+81'), isTrue);
      expect(Countries.jpn.matchesQuery('JPY'), isTrue);
      expect(Countries.jpn.matchesQuery('日本', locale: const Locale('zh', 'HK')),
          isTrue);
      expect(Countries.jpn.matchesQuery(Countries.jpn.flagEmoji), isTrue);
      expect(Countries.jpn.matchesQuery('zzzzz'), isFalse);
    });
  });

  group('LocaleExtension', () {
    test('toCountry and matchesCountry', () {
      expect(const Locale('zh', 'HK').toCountry, Countries.hkg);
      expect(const Locale('en', 'us').toCountry, Countries.usa);
      expect(const Locale('en').toCountry, isNull);
      expect(const Locale('en', 'US').matchesCountry(Countries.usa), isTrue);
      expect(const Locale('en', 'us').matchesCountry(Countries.usa), isTrue);
      expect(const Locale('en').matchesCountry(Countries.usa), isFalse);
    });
  });

  group('CountryUtils', () {
    test('fromAlpha2, fromAlpha3, fromNumber, fromCode', () {
      expect(CountryUtils.fromAlpha2('us'), Countries.usa);
      expect(CountryUtils.fromAlpha2(' HK '), Countries.hkg);
      expect(CountryUtils.fromAlpha2('XX'), isNull);

      expect(CountryUtils.fromAlpha3('jpn'), Countries.jpn);
      expect(CountryUtils.fromAlpha3('ZZZ'), isNull);

      expect(CountryUtils.fromNumber('840'), Countries.usa);
      expect(CountryUtils.fromNumber('4'), Countries.afg);
      expect(CountryUtils.fromNumber('004'), Countries.afg);
      expect(CountryUtils.fromNumber('abc'), isNull);

      expect(CountryUtils.fromCode('gb'), Countries.gbr);
      expect(CountryUtils.fromCode('GBR'), Countries.gbr);
      expect(CountryUtils.fromCode('826'), Countries.gbr);
    });

    test('fromFlagEmoji', () {
      expect(CountryUtils.fromFlagEmoji(Countries.hkg.flagEmoji), Countries.hkg);
      expect(CountryUtils.fromFlagEmoji(Countries.usa.flagEmoji), Countries.usa);
      expect(CountryUtils.fromFlagEmoji('invalid'), isNull);
    });

    test('fromCallingCode and fromPhoneNumber', () {
      expect(CountryUtils.fromCallingCode('+852'), [Countries.hkg]);
      expect(CountryUtils.fromCallingCode('00852'), [Countries.hkg]);
      expect(CountryUtils.fromCallingCode('1'), contains(Countries.usa));
      expect(CountryUtils.fromCallingCode('1'), contains(Countries.can));

      expect(CountryUtils.fromPhoneNumber('+852 9123 4567'), Countries.hkg);
      expect(CountryUtils.fromPhoneNumber('+1 415 555 0123'), Countries.usa);
      expect(CountryUtils.fromPhoneNumber('+1 242 555 0100'), Countries.bhs);
      expect(CountryUtils.fromPhoneNumber('0044 7911 123456'), Countries.gbr);
      expect(CountryUtils.fromPhoneNumber('not-a-phone'), isNull);
    });

    test('fromCurrencyCode and fromLanguageCode', () {
      final eurCountries = CountryUtils.fromCurrencyCode('eur');
      expect(eurCountries, contains(Countries.deu));
      expect(eurCountries, contains(Countries.fra));

      final zhCountries = CountryUtils.fromLanguageCode('zh');
      expect(zhCountries, contains(Countries.chn));
      expect(zhCountries, contains(Countries.hkg));
    });

    test('fromName and parse', () {
      expect(CountryUtils.fromName('Hong Kong'), Countries.hkg);
      expect(CountryUtils.fromName('Deutschland'), Countries.deu);
      expect(CountryUtils.fromName('英國', locale: const Locale('zh', 'HK')),
          Countries.gbr);

      expect(CountryUtils.parse('US'), Countries.usa);
      expect(CountryUtils.parse('USA'), Countries.usa);
      expect(CountryUtils.parse('840'), Countries.usa);
      expect(CountryUtils.parse(Countries.jpn.flagEmoji), Countries.jpn);
      expect(CountryUtils.parse('+852'), Countries.hkg);
      expect(CountryUtils.parse('Germany'), Countries.deu);
    });

    test('search ranks exact matches before prefix and substring matches', () {
      final results = CountryUtils.search(
        'US',
        locale: const Locale('en', 'US'),
      );
      expect(results.first, Countries.usa);

      final nameResults = CountryUtils.search(
        'united',
        locale: const Locale('en', 'US'),
      );
      expect(nameResults, containsAll([Countries.usa, Countries.gbr, Countries.are]));
    });

    test('fromCoordinate and nearestTo', () {
      // Tokyo coordinates -> Japan
      expect(CountryUtils.fromCoordinate(35.6762, 139.6503), Countries.jpn);
      // London coordinates -> UK
      expect(CountryUtils.fromCoordinate(51.5074, -0.1278), Countries.gbr);
      // Ocean coordinate returns null
      expect(CountryUtils.fromCoordinate(0.0, -140.0), isNull);
      // Nearest to Tokyo
      expect(CountryUtils.nearestTo(35.6762, 139.6503), Countries.jpn);
      expect(
        () => CountryUtils.nearestTo(0, 0, countries: const []),
        throwsStateError,
      );
    });
  });

  group('Geo and VAT extensions', () {
    test('Coordinate and Country distance and contains', () {
      final km = Countries.gbr.distanceTo(
        Countries.fra,
        unit: DistanceUnit.kilometres,
      );
      final miles = Countries.gbr.distanceTo(
        Countries.fra,
        unit: DistanceUnit.miles,
      );
      expect(km, greaterThan(500));
      expect(km, lessThan(1500));
      expect(miles, closeTo(km * 0.621371, 2));
      expect(Countries.jpn.containsCoordinate(35.6762, 139.6503), isTrue);
      expect(Countries.jpn.containsCoordinate(51.5074, -0.1278), isFalse);

      // Antimeridian crossing box
      const box = BoundingBox(
        southwest: Coordinate(latitude: -20, longitude: 170),
        northeast: Coordinate(latitude: -10, longitude: -170),
      );
      expect(box.contains(const Coordinate(latitude: -15, longitude: 175)), isTrue);
      expect(box.contains(const Coordinate(latitude: -15, longitude: -175)), isTrue);
      expect(box.contains(const Coordinate(latitude: -15, longitude: 0)), isFalse);
      expect(box.center.longitude.abs(), closeTo(180, 0.001));
    });

    test('VAT calculations', () {
      expect(Countries.deu.hasVat, isTrue);
      expect(Countries.deu.calculateVat(100), closeTo(19, 0.001));
      expect(Countries.deu.addVat(100), closeTo(119, 0.001));
      expect(Countries.deu.vatRates!.netFromGross(119), closeTo(100, 0.001));
      expect(
        Countries.deu.calculateVat(100, rate: Countries.deu.vatRates!.reduced.first),
        closeTo(7, 0.001),
      );

      expect(Countries.usa.hasVat, isFalse);
      expect(Countries.usa.calculateVat(100), isNull);
      expect(Countries.usa.addVat(100), 100);
    });
  });

  group('CountryIterableExtension', () {
    test('sort, prioritize, exclude, filter, group', () {
      const sample = [Countries.jpn, Countries.usa, Countries.deu, Countries.hkg];

      final byName = sample.sortedByName(const Locale('en', 'US'));
      expect(
        byName.map((c) => c.alpha2).toList(),
        ['DE', 'HK', 'JP', 'US'],
      );

      final byDial = sample.sortedByCallingCode();
      expect(
        byDial.map((c) => c.alpha2).toList(),
        ['US', 'DE', 'JP', 'HK'],
      );

      final prioritized = sample.prioritize(const [Countries.hkg, Countries.usa]);
      expect(
        prioritized.map((c) => c.alpha2).toList(),
        ['HK', 'US', 'JP', 'DE'],
      );

      final excluded = sample.exclude(const [Countries.usa]);
      expect(excluded, isNot(contains(Countries.usa)));
      expect(excluded.length, 3);

      expect(Countries.values.whereEuMember(), contains(Countries.deu));
      expect(Countries.values.whereEuMember(), isNot(contains(Countries.gbr)));
      expect(Countries.values.whereG7Member(), contains(Countries.jpn));
      expect(Countries.values.whereContinent(Continent.asia),
          contains(Countries.hkg));

      final grouped = sample.groupByFirstLetter(const Locale('en', 'US'));
      expect(grouped.keys.toList(), ['G', 'H', 'J', 'U']);
    });
  });

  group('BuildContextCountryExtension', () {
    testWidgets('resolves currentLocale, currentCountry, localizedCountryName',
        (tester) async {
      Locale? locale;
      Country? country;
      String? hkgName;

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Localizations(
            locale: const Locale('zh', 'HK'),
            delegates: const [DefaultWidgetsLocalizations.delegate],
            child: Builder(
              builder: (context) {
                locale = context.currentLocale;
                country = context.currentCountry;
                hkgName = context.localizedCountryName(Countries.hkg);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(locale, const Locale('zh', 'HK'));
      expect(country, Countries.hkg);
      expect(hkgName, '香港');
    });
  });
}
