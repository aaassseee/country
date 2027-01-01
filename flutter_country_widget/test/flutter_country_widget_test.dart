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

      expect(find.text('Hong Kong'), findsOneWidget);
      expect(find.text('852'), findsOneWidget);
      expect(find.text('HKD'), findsOneWidget);
    });

    testWidgets(
        'CountryDropdownButton syncs updated initialCountry and respects disabled state',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CountryDropdownButton(
              selectableCountries: const [Countries.hkg, Countries.jpn],
              initialCountry: Countries.hkg,
              disabledHint: const Text('Disabled'),
              itemBuilder: (context, country) => Text(country.alpha2),
            ),
          ),
        ),
      );

      expect(find.text('HK'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CountryDropdownButton(
              selectableCountries: const [Countries.hkg, Countries.jpn],
              initialCountry: Countries.jpn,
              itemBuilder: (context, country) => Text(country.alpha2),
            ),
          ),
        ),
      );

      expect(find.text('JP'), findsOneWidget);
    });
  });

  group('CountryFlag', () {
    testWidgets(
        'renders crisp vector flag by default, plus emoji and alpha-2 modes',
        (tester) async {
      final semanticsHandle = tester.ensureSemantics();

      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('en', 'US'),
          home: Scaffold(
            body: Column(
              children: [
                CountryFlag(country: Countries.usa),
                CountryFlag(
                  country: Countries.hkg,
                  displayMode: CountryFlagDisplayMode.emoji,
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

      // Default mode renders vector SVG flag (works on Web, Desktop & Mobile).
      expect(find.byKey(const Key('svgFlag')), findsOneWidget);
      expect(find.text(Countries.hkg.flagEmoji), findsOneWidget);
      expect(find.text('JP'), findsOneWidget);
      expect(find.bySemanticsLabel('United States'), findsOneWidget);
      expect(find.bySemanticsLabel('Hong Kong'), findsOneWidget);
      expect(find.bySemanticsLabel('Japan'), findsOneWidget);

      semanticsHandle.dispose();
    });

    testWidgets('supports custom flag builder with Semantics preserved',
        (tester) async {
      final semanticsHandle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: CountryFlag(
              country: Countries.deu,
              builder: (context, country) => Text('SVG:${country.alpha3}'),
            ),
          ),
        ),
      );

      expect(find.text('SVG:DEU'), findsOneWidget);
      expect(find.bySemanticsLabel('Germany'), findsOneWidget);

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

  group('CountryChipList', () {
    testWidgets(
        'wrap mode caps rendered chips for all 249 countries and supports remove & expand',
        (tester) async {
      var selected = List<Country>.of(Countries.values);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => SingleChildScrollView(
                child: CountryChipList(
                  countries: selected,
                  maxVisibleChips: 10,
                  onDeleted: (country) {
                    setState(() {
                      selected = selected.exclude([country]);
                    });
                  },
                ),
              ),
            ),
          ),
        ),
      );

      // Only 10 chips are built instead of all 249!
      expect(find.byType(CountryChip), findsNWidgets(10));
      expect(find.text('+${Countries.values.length - 10} more'), findsOneWidget);

      // Removing a chip updates smoothly while still capping at 10 chips.
      await tester.tap(
        find
            .descendant(
              of: find.byType(InputChip).first,
              matching: find.byType(Icon),
            )
            .first,
      );
      await tester.pump();
      expect(selected.length, Countries.values.length - 1);
      expect(find.byType(CountryChip), findsNWidgets(10));
      expect(find.text('+${Countries.values.length - 11} more'), findsOneWidget);
    });

    testWidgets('horizontal mode virtualizes all 249 chips lazily',
        (tester) async {
      Country? deleted;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: CountryChipList(
              countries: Countries.values,
              layout: CountryChipListLayout.horizontal,
              onDeleted: (country) => deleted = country,
            ),
          ),
        ),
      );

      final builtChips = tester.widgetList(find.byType(CountryChip)).length;
      expect(builtChips, greaterThan(0));
      expect(builtChips, lessThan(30));

      await tester.tap(
        find
            .descendant(
              of: find.byType(InputChip).first,
              matching: find.byType(Icon),
            )
            .first,
      );
      await tester.pump();
      expect(deleted, isNotNull);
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

    testWidgets(
        'supports granular builders, header/footer, custom matcher & comparator',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: CountryPicker(
              selectableCountries: const [Countries.jpn, Countries.hkg],
              favoriteCountries: const [Countries.jpn],
              header: const Text('PICKER HEADER'),
              footer: const Text('PICKER FOOTER'),
              sectionHeaderBuilder: (context, title) => Text('SEC:$title'),
              searchFieldBuilder: (context, controller, onChanged, onClear) =>
                  TextField(
                key: const Key('custom-search'),
                controller: controller,
                onChanged: onChanged,
              ),
              flagBuilder: (context, country) => Text('F:${country.alpha2}'),
              titleBuilder: (context, country) => Text('T:${country.alpha3}'),
              subtitleBuilder: (context, country) =>
                  Text('S:${country.currencyCode}'),
              trailingBuilder: (context, country, isSelected) =>
                  Text('R:${country.dialCode}'),
              filterMatcher: (country, query, locale) =>
                  country.currencyCode.toLowerCase() == query.toLowerCase(),
              emptyText: 'Nothing matched!',
              onSelected: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('PICKER HEADER'), findsOneWidget);
      expect(find.text('PICKER FOOTER'), findsOneWidget);
      expect(find.text('SEC:Popular'), findsOneWidget);
      expect(find.text('F:JP'), findsOneWidget);
      expect(find.text('T:JPN'), findsOneWidget);
      expect(find.text('S:JPY'), findsOneWidget);
      expect(find.text('R:+81'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('custom-search')), 'hkd');
      await tester.pump();
      expect(find.text('T:HKG'), findsOneWidget);
      expect(find.text('T:JPN'), findsNothing);

      await tester.enterText(find.byKey(const Key('custom-search')), 'xyz');
      await tester.pump();
      expect(find.text('Nothing matched!'), findsOneWidget);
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

    testWidgets(
        'supports custom itemBuilder, chipBuilder, summary & confirm builders',
        (tester) async {
      List<Country>? confirmed;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: CountryMultiPicker(
              selectableCountries: const [Countries.hkg, Countries.jpn],
              initialSelectedCountries: const [Countries.hkg],
              selectionSummaryBuilder: (context, selected, max) =>
                  Text('COUNT=${selected.length}'),
              chipBuilder: (context, country, onRemove) => TextButton(
                onPressed: onRemove,
                child: Text('CHIP:${country.alpha2}'),
              ),
              itemBuilder: (context, country, isSelected, isDisabled, onToggle) =>
                  ListTile(
                title: Text('ROW:${country.alpha2}:$isSelected'),
                onTap: onToggle,
              ),
              confirmButtonBuilder: (context, selected, onConfirm) =>
                  ElevatedButton(
                onPressed: onConfirm,
                child: Text('SAVE (${selected.length})'),
              ),
              onConfirm: (list) => confirmed = list,
            ),
          ),
        ),
      );

      expect(find.text('COUNT=1'), findsOneWidget);
      expect(find.text('CHIP:HK'), findsOneWidget);
      expect(find.text('ROW:HK:true'), findsOneWidget);

      await tester.tap(find.text('ROW:JP:false'));
      await tester.pump();
      expect(find.text('COUNT=2'), findsOneWidget);

      await tester.tap(find.text('SAVE (2)'));
      await tester.pump();
      expect(confirmed, [Countries.hkg, Countries.jpn]);
    });

    testWidgets(
        'selects all 249 countries and removes chips without building all 249 chips',
        (tester) async {
      List<Country>? latest;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: CountryMultiPicker(
              selectableCountries: Countries.values,
              onSelectionChanged: (list) => latest = list,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Select all'));
      await tester.pump();

      expect(latest?.length, Countries.values.length);
      expect(find.text('${Countries.values.length} selected'), findsOneWidget);

      // Horizontal chip strip is virtualized: far fewer than 249 CountryChips built.
      final builtChips = tester.widgetList(find.byType(CountryChip)).length;
      expect(builtChips, greaterThan(0));
      expect(builtChips, lessThan(30));

      // Remove first visible chip.
      await tester.tap(
        find
            .descendant(
              of: find.byType(InputChip).first,
              matching: find.byType(Icon),
            )
            .first,
      );
      await tester.pump();
      expect(latest?.length, Countries.values.length - 1);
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

    testWidgets('supports custom pickerLauncher and placeholderBuilder',
        (tester) async {
      Country? selected;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: CountryPickerFormField(
              placeholderBuilder: (_) => const Text('Tap to launch custom'),
              pickerLauncher: (context, current) async => Countries.deu,
              onChanged: (value) => selected = value,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Tap to launch custom'));
      await tester.pumpAndSettle();

      expect(selected, Countries.deu);
      expect(find.text('Germany'), findsOneWidget);
    });
  });

  group('CountryDropdownMenu', () {
    testWidgets('renders M3 dropdown menu, filters, and calls onSelected',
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

      await tester.tap(find.byType(CountryDropdownMenu));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Japan').last);
      await tester.pumpAndSettle();

      expect(selected, Countries.jpn);
    });

    testWidgets('virtualizes all 249 countries lazily without eager build',
        (tester) async {
      Country? selected;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: CountryDropdownMenu(
              selectableCountries: Countries.values,
              menuHeight: 300,
              onSelected: (value) => selected = value,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(CountryDropdownMenu));
      await tester.pumpAndSettle();

      // Only visible rows + cache extent are built (far fewer than 249).
      final builtFlags = tester.widgetList(find.byType(CountryFlag)).length;
      expect(builtFlags, greaterThan(0));
      expect(builtFlags, lessThan(40));

      // Typing filters instantly and allows selecting a distant country.
      await tester.enterText(find.byType(TextField), 'japan');
      await tester.pump();
      await tester.tap(find.text('Japan').last);
      await tester.pumpAndSettle();

      expect(selected, Countries.jpn);
    });

    testWidgets('supports custom entryBuilder', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: CountryDropdownMenu(
              selectableCountries: const [Countries.hkg],
              initialSelection: Countries.hkg,
              entryBuilder: (context, country) => DropdownMenuEntry<Country>(
                value: country,
                label: 'CUSTOM-${country.alpha3}',
              ),
            ),
          ),
        ),
      );

      expect(find.text('CUSTOM-HKG'), findsAtLeastNWidgets(1));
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

    testWidgets('supports countryController and custom prefixBuilder',
        (tester) async {
      final countryController = ValueNotifier<Country>(Countries.usa);
      addTearDown(countryController.dispose);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: CountryPhoneNumberField(
              countryController: countryController,
              prefixBuilder: (context, country, onTap) => TextButton(
                onPressed: onTap,
                child: Text('PREFIX:${country.alpha2}'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('PREFIX:US'), findsOneWidget);

      // Programmatically update country via controller
      countryController.value = Countries.jpn;
      await tester.pump();
      expect(find.text('PREFIX:JP'), findsOneWidget);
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

      // Custom optional helper text
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CountryPostalCodeField(
              country: Countries.hkg,
              optionalHelperTextBuilder: (_, c) => 'No postcode in ${c.alpha2}',
            ),
          ),
        ),
      );
      expect(find.text('No postcode in HK'), findsOneWidget);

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

  group('CountryWidgetTheme', () {
    testWidgets('propagates theme defaults across widgets and supports lerp',
        (tester) async {
      final formKey = GlobalKey<FormState>();

      const themeA = CountryWidgetTheme(
        favoriteCountries: [Countries.jpn],
        excludedCountries: [Countries.usa],
        emptyResultsText: 'Custom empty from theme',
        invalidPhoneLengthMessage: 'Bad phone length from theme',
        postalCodeRequiredMessage: 'ZIP needed from theme',
        flagSize: 20,
      );
      final themeB = themeA.copyWith(flagSize: 30);
      expect(themeA.lerp(themeB, 0.5).flagSize, closeTo(25, 0.001));

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          theme: ThemeData(extensions: const [themeA]),
          home: Scaffold(
            body: Form(
              key: formKey,
              child: Column(
                children: [
                  CountryPhoneNumberField(
                    initialCountry: Countries.hkg,
                    initialNumber: '123',
                    validateLength: true,
                  ),
                  const CountryPostalCodeField(country: Countries.usa),
                  Expanded(
                    child: CountryPicker(
                      selectableCountries: const [
                        Countries.hkg,
                        Countries.jpn,
                        Countries.usa,
                      ],
                      onSelected: (_) {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // Excluded USA from theme should not appear; JPN favorite section should appear
      expect(find.text('Popular'), findsOneWidget);
      expect(find.text('United States'), findsNothing);

      // Trigger form validation to verify theme messages
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Bad phone length from theme'), findsOneWidget);
      expect(find.text('ZIP needed from theme'), findsOneWidget);

      // Verify emptyResultsText from theme
      await tester.enterText(
        find.descendant(
          of: find.byType(CountryPicker),
          matching: find.byType(TextField),
        ),
        'zzzzzz',
      );
      await tester.pump();
      expect(find.text('Custom empty from theme'), findsOneWidget);
    });
  });
}
