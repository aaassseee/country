import 'package:country_subdivision/country_subdivision.dart';
import 'package:test/test.dart';

void main() {
  test('creates subdivision from json', () {
    final subdivision = CountrySubdivision.fromJson(
      {
        'name': 'Alaska',
        'code': 'AK',
        'unofficial_names': ['Alaska'],
        'geo': {
          'latitude': 64.2008413,
          'longitude': -149.4936733,
          'min_latitude': 51.214766,
          'min_longitude': 172.4445167,
          'max_latitude': 71.3868712,
          'max_longitude': -129.9945562,
        },
        'translations': {'en': 'Alaska'},
        'type': 'state',
      },
      alpha2: 'US',
      alpha3: 'USA',
      code: 'AK',
    );

    expect(subdivision.alpha2, 'US');
    expect(subdivision.code, 'AK');
    expect(subdivision.fullCode, 'US-AK');
    expect(subdivision.name, 'Alaska');
    expect(subdivision.geo?.coordinate.latitude, 64.2008413);
    expect(subdivision.translations['en'], 'Alaska');
    expect(subdivision.type, 'state');
    expect(subdivision.comments, isNull);

    final sameSubdivision = CountrySubdivision.fromJson(
      {
        'name': 'Alaska',
        'code': 'AK',
        'unofficial_names': ['Alaska'],
        'geo': {
          'latitude': 64.2008413,
          'longitude': -149.4936733,
          'min_latitude': 51.214766,
          'min_longitude': 172.4445167,
          'max_latitude': 71.3868712,
          'max_longitude': -129.9945562,
        },
        'translations': {'en': 'Alaska'},
        'type': 'state',
      },
      alpha2: 'US',
      alpha3: 'USA',
      code: 'AK',
    );
    expect(subdivision, sameSubdivision);
  });

  test('finds generated subdivision by country and code', () {
    final alaska = CountrySubdivisions.byCode('us', 'ak');

    expect(alaska.fullCode, 'US-AK');
    expect(CountrySubdivisions.byCountry('US'), contains(alaska));
    expect(CountrySubdivisions.maybeByCode('US', 'UNKNOWN'), isNull);
  });

  test('carries subdivision comments', () {
    // Outlying areas in the source data reference their own country entry.
    expect(
      CountrySubdivisions.byCode('US', 'AS').comments,
      'see also separate entry under AS',
    );
    expect(CountrySubdivisions.byCode('US', 'AK').comments, isNull);
  });

  test('keeps partially available geo data', () {
    final subdivision = CountrySubdivision.fromJson(
      {
        'name': 'Hauts-de-France',
        'code': 'HDF',
        'geo': {
          'longitude': 2.81877,
        },
      },
      alpha2: 'FR',
      alpha3: 'FRA',
      code: 'HDF',
    );

    expect(subdivision.geo?.coordinate.latitude, isNull);
    expect(subdivision.geo?.coordinate.longitude, 2.81877);
    expect(subdivision.geo?.maxCoordinate, isNull);
    expect(subdivision.geo?.minCoordinate, isNull);
  });

  test('includes updated subdivision data from submodule', () {
    final hautsDeFrance = CountrySubdivisions.byCode('FR', 'HDF');
    expect(hautsDeFrance.geo?.coordinate.latitude, 49.916667);
    expect(hautsDeFrance.geo?.coordinate.longitude, 2.7);

    // Algeria's ten provinces created in 2019 (49..58).
    expect(CountrySubdivisions.byCode('DZ', '49').name, 'Timimoun');
    expect(CountrySubdivisions.byCode('DZ', '58').name, 'El Meniaa');

    // Cagliari has coordinates without a bounding box.
    final cagliari = CountrySubdivisions.byCode('IT', 'CA');
    expect(cagliari.geo?.coordinate.latitude, isNotNull);
    expect(cagliari.geo?.coordinate.longitude, isNotNull);
    expect(cagliari.geo?.maxCoordinate, isNull);
    expect(cagliari.geo?.minCoordinate, isNull);
  });

  test('generated subdivisions have consistent lookup data', () {
    final fullCodes = <String>{};

    for (final entry in CountrySubdivisions.byCountryCode.entries) {
      for (final subdivision in entry.value) {
        expect(subdivision.alpha2, entry.key);
        expect(CountrySubdivisions.byCountry(subdivision.alpha2),
            contains(subdivision));
        expect(
          CountrySubdivisions.maybeByCode(
            subdivision.alpha2,
            subdivision.code,
          ),
          subdivision,
        );
        expect(fullCodes.add(subdivision.fullCode), isTrue,
            reason: 'Duplicate subdivision code: ${subdivision.fullCode}');
      }
    }

    expect(CountrySubdivisions.values, hasLength(fullCodes.length));
  });
}
