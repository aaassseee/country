import 'package:flutter/material.dart';
import 'package:flutter_country_widget/flutter_country_widget.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CountryDropdownButton', () {
    testWidgets(
        'CountryDropdownButton renders initial country and calls onChanged',
        (tester) async {
      Country? selected;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CountryDropdownButton(
              selectableCountries: const [Countries.hkg, Countries.jpn],
              initialCountry: Countries.hkg,
              itemBuilder: (context, country) => Text(country.alpha2),
              onChanged: (country) => selected = country,
            ),
          ),
        ),
      );

      expect(find.text('HK'), findsOneWidget);

      await tester.tap(find.text('HK'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('JP').last);
      await tester.pumpAndSettle();

      expect(selected, Countries.jpn);
    });

    testWidgets('CountryDropdownButton.predefined renders supported types',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: Column(
              children: [
                CountryDropdownButton.predefined(
                  type: CountryDropDownButtonType.name,
                  selectableCountries: const [Countries.hkg],
                  initialCountry: Countries.hkg,
                  showFlagEmoji: false,
                  onChanged: (_) {},
                ),
                CountryDropdownButton.predefined(
                  type: CountryDropDownButtonType.callingCode,
                  selectableCountries: const [Countries.hkg],
                  initialCountry: Countries.hkg,
                  showFlagEmoji: false,
                  onChanged: (_) {},
                ),
                CountryDropdownButton.predefined(
                  type: CountryDropDownButtonType.currency,
                  selectableCountries: const [Countries.hkg],
                  initialCountry: Countries.hkg,
                  showFlagEmoji: false,
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Hong Kong'), findsAtLeastNWidgets(1));
      expect(find.text('852'), findsOneWidget);
      expect(find.text('HKD'), findsOneWidget);
    });
  });

  group('CountryFlag', () {
    testWidgets('renders emoji or alpha-2 badge with accessible semantics',
        (tester) async {
      final semanticsHandle = tester.ensureSemantics();

      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('en', 'US'),
          home: Scaffold(
            body: Column(
              children: [
                CountryFlag(
                  country: Countries.hkg,
                  useAlpha2BadgeOnWindows: false,
                ),
                CountryFlag(
                  country: Countries.jpn,
                  forceAlpha2Badge: true,
                  shape: CountryFlagShape.roundedRectangle,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text(Countries.hkg.flagEmoji), findsOneWidget);
      expect(find.text('JP'), findsOneWidget);
      expect(find.bySemanticsLabel('Hong Kong'), findsOneWidget);
      expect(find.bySemanticsLabel('Japan'), findsOneWidget);

      semanticsHandle.dispose();
    });
  });

  group('CountryChip', () {
    testWidgets('renders variants and handles selection / deletion / tap',
        (tester) async {
      bool? filterSelected;
      var deleted = false;
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: Wrap(
              children: [
                CountryChip(
                  country: Countries.hkg,
                  showFlag: false,
                  labelType: CountryChipLabelType.callingCode,
                  onPressed: () => tapped = true,
                ),
                CountryChip(
                  country: Countries.jpn,
                  showFlag: false,
                  selected: false,
                  onSelected: (value) => filterSelected = value,
                ),
                CountryChip(
                  country: Countries.usa,
                  showFlag: false,
                  labelType: CountryChipLabelType.currency,
                  onDeleted: () => deleted = true,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('+852'), findsOneWidget);
      expect(find.text('Japan'), findsOneWidget);
      expect(find.text('USD'), findsOneWidget);

      await tester.tap(find.text('+852'));
      await tester.tap(find.text('Japan'));
      await tester.tap(
        find.descendant(
          of: find.byType(InputChip),
          matching: find.byType(Icon),
        ),
      );
      await tester.pump();

      expect(tapped, isTrue);
      expect(filterSelected, isTrue);
      expect(deleted, isTrue);
    });
  });

  group('CountryPicker', () {
    testWidgets('filters countries via search, shows favorites, and selects',
        (tester) async {
      Country? selected;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: CountryPicker(
              selectableCountries: const [
                Countries.hkg,
                Countries.jpn,
                Countries.usa,
                Countries.deu,
              ],
              favoriteCountries: const [Countries.hkg],
              showCallingCode: true,
              onSelected: (country) => selected = country,
            ),
          ),
        ),
      );

      expect(find.text('Popular'), findsOneWidget);
      expect(find.text('All countries'), findsOneWidget);
      expect(find.text('+852'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'germ');
      await tester.pump();

      expect(find.text('Germany'), findsOneWidget);
      expect(find.text('Japan'), findsNothing);

      await tester.tap(find.text('Germany'));
      await tester.pump();

      expect(selected, Countries.deu);

      // Empty state
      await tester.enterText(find.byType(TextField), 'zzzzzz');
      await tester.pump();
      expect(find.text('No countries found'), findsOneWidget);
    });

    testWidgets('showCountryPickerBottomSheet returns picked country',
        (tester) async {
      Country? result;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await showCountryPickerBottomSheet(
                    context: context,
                    title: 'Pick a country',
                    selectableCountries: const [Countries.hkg, Countries.jpn],
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Pick a country'), findsOneWidget);
      await tester.tap(find.text('Japan'));
      await tester.pumpAndSettle();

      expect(result, Countries.jpn);
    });

    testWidgets('showCountryPickerDialog returns picked country',
        (tester) async {
      Country? result;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  result = await showCountryPickerDialog(
                    context: context,
                    selectableCountries: const [Countries.hkg, Countries.jpn],
                  );
                },
                child: const Text('Open Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Hong Kong'));
      await tester.pumpAndSettle();

      expect(result, Countries.hkg);
    });
  });

  group('CountryMultiPicker', () {
    testWidgets('supports multi-selection, maxSelections, and confirmation',
        (tester) async {
      List<Country>? confirmed;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: CountryMultiPicker(
              selectableCountries: const [
                Countries.hkg,
                Countries.jpn,
                Countries.usa,
              ],
              initialSelectedCountries: const [Countries.hkg],
              maxSelections: 2,
              onConfirm: (list) => confirmed = list,
            ),
          ),
        ),
      );

      expect(find.text('1 / 2 selected'), findsOneWidget);

      await tester.tap(find.text('Japan'));
      await tester.pump();
      expect(find.text('2 / 2 selected'), findsOneWidget);

      // Third selection is blocked because maxSelections == 2
      await tester.tap(find.text('United States'));
      await tester.pump();
      expect(find.text('2 / 2 selected'), findsOneWidget);

      await tester.tap(find.text('Done'));
      await tester.pump();

      expect(confirmed, [Countries.hkg, Countries.jpn]);
    });
  });

  group('CountryPickerFormField', () {
    testWidgets('validates inside Form, selects country, and clears',
        (tester) async {
      final formKey = GlobalKey<FormState>();
      Country? latest;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: Form(
              key: formKey,
              child: CountryPickerFormField(
                selectableCountries: const [Countries.hkg, Countries.jpn],
                pickerMode: CountryPickerMode.dialog,
                allowClear: true,
                hintText: 'Choose country',
                validator: (value) =>
                    value == null ? 'Country is required' : null,
                onChanged: (value) => latest = value,
              ),
            ),
          ),
        ),
      );

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Country is required'), findsOneWidget);

      await tester.tap(find.text('Choose country'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Japan'));
      await tester.pumpAndSettle();

      expect(latest, Countries.jpn);
      expect(formKey.currentState!.validate(), isTrue);

      await tester.tap(find.byIcon(Icons.clear));
      await tester.pump();
      expect(latest, isNull);
    });
  });

  group('CountryDropdownMenu', () {
    testWidgets('renders M3 dropdown menu and calls onSelected',
        (tester) async {
      Country? selected;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: CountryDropdownMenu(
              selectableCountries: const [Countries.hkg, Countries.jpn],
              initialSelection: Countries.hkg,
              onSelected: (value) => selected = value,
            ),
          ),
        ),
      );

      expect(find.text('Hong Kong'), findsAtLeastNWidgets(1));

      await tester.tap(find.byType(DropdownMenu<Country>));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Japan').last);
      await tester.pumpAndSettle();

      expect(selected, Countries.jpn);
    });
  });

  group('CountryPhoneNumberField', () {
    testWidgets(
        'emits E.164 value, validates length, and auto-detects country on paste',
        (tester) async {
      final formKey = GlobalKey<FormState>();
      CountryPhoneNumber? phone;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: Form(
              key: formKey,
              child: CountryPhoneNumberField(
                initialCountry: Countries.usa,
                validateLength: true,
                onChanged: (value) => phone = value,
              ),
            ),
          ),
        ),
      );

      expect(find.text('+1'), findsOneWidget);

      // Too short for US (10 digits expected)
      await tester.enterText(find.byType(TextFormField), '12345');
      await tester.pump();
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Invalid phone number length'), findsOneWidget);

      // Paste international Hong Kong number -> auto-switches to HK (+852)
      await tester.enterText(find.byType(TextFormField), '+852 9123 4567');
      await tester.pump();

      expect(find.text('+852'), findsOneWidget);
      expect(phone?.country, Countries.hkg);
      expect(phone?.e164, '+85291234567');
      expect(phone?.isValidLength, isTrue);
      expect(formKey.currentState!.validate(), isTrue);
    });
  });

  group('CountryPostalCodeField', () {
    testWidgets('validates postal format, uppercases, and hides when optional',
        (tester) async {
      final formKey = GlobalKey<FormState>();
      String? lastValue;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: CountryPostalCodeField(
                country: Countries.gbr,
                onChanged: (value) => lastValue = value,
              ),
            ),
          ),
        ),
      );

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Postal code is required'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'invalid');
      await tester.pump();
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Invalid postal code'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), 'sw1a 1aa');
      await tester.pump();
      expect(lastValue, 'SW1A 1AA');
      expect(formKey.currentState!.validate(), isTrue);

      // Hide when country doesn't use postal codes (Hong Kong)
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: CountryPostalCodeField(
              country: Countries.hkg,
              hideWhenNotRequired: true,
            ),
          ),
        ),
      );

      expect(find.byType(TextFormField), findsNothing);
    });
  });
}
