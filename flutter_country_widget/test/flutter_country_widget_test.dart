import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
        'CountryDropdownButton syncs updated initialCountry, respects disabled state, and works in unbounded Row',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CountryDropdownButton(
              selectableCountries: const [Countries.hkg, Countries.jpn],
              disabledHint: const Text('Disabled'),
              itemBuilder: (context, country) => Text(country.alpha2),
            ),
          ),
        ),
      );

      expect(find.text('Disabled'), findsOneWidget);
      await tester.tap(find.byType(CountryDropdownButton));
      await tester.pumpAndSettle();
      expect(find.text('JP'), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CountryDropdownButton(
              selectableCountries: const [
                Countries.hkg,
                Countries.hkg,
                Countries.jpn,
              ],
              initialCountry: Countries.hkg,
              onChanged: (_) {},
              itemBuilder: (context, country) => Text(country.alpha2),
            ),
          ),
        ),
      );

      expect(find.text('HK'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                CountryDropdownButton.predefined(
                  type: CountryDropDownButtonType.name,
                  selectableCountries: const [Countries.hkg, Countries.jpn],
                  initialCountry: Countries.jpn,
                  onChanged: (_) {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Japan'), findsOneWidget);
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

      // Tapping +N more expands and reveals Show less; tapping Show less collapses.
      await tester.tap(find.text('+${Countries.values.length - 11} more'));
      await tester.pump();
      expect(find.text('Show less'), findsOneWidget);
      expect(find.byType(CountryChip), findsNWidgets(selected.length));

      await tester.ensureVisible(find.text('Show less'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Show less'));
      await tester.pump();
      expect(find.byType(CountryChip), findsNWidgets(10));
    });

    testWidgets(
        'handles duplicate countries and initiallyExpanded with expandable=false without +0 more',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('en', 'US'),
          home: Scaffold(
            body: CountryChipList(
              countries: [Countries.usa, Countries.usa, Countries.jpn],
              maxVisibleChips: 2,
              initiallyExpanded: true,
              expandable: false,
            ),
          ),
        ),
      );

      expect(find.byType(CountryChip), findsNWidgets(2));
      expect(find.text('+1 more'), findsOneWidget);
      expect(find.text('+0 more'), findsNothing);
    });

    testWidgets(
        'CountryChip supports combined onSelected + onDeleted and plain tooltip',
        (tester) async {
      var selectedToggled = false;
      var deleted = false;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: Column(
              children: [
                CountryChip(
                  country: Countries.jpn,
                  onSelected: (_) => selectedToggled = true,
                  onDeleted: () => deleted = true,
                ),
                const CountryChip(
                  country: Countries.hkg,
                  tooltip: 'Hong Kong tip',
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(InputChip), findsOneWidget);
      expect(find.byTooltip('Hong Kong tip'), findsOneWidget);

      await tester.tap(find.text('Japan'));
      await tester.pump();
      expect(selectedToggled, isTrue);

      await tester.tap(
        find.descendant(
          of: find.byType(InputChip),
          matching: find.byType(Icon),
        ),
      );
      await tester.pump();
      expect(deleted, isTrue);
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
      final searchController = TextEditingController();
      addTearDown(searchController.dispose);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: CountryPicker(
              selectableCountries: const [
                Countries.hkg,
                Countries.jpn,
                Countries.usa,
              ],
              favoriteCountries: const [Countries.jpn],
              searchController: searchController,
              comparator: (a, b) => b.alpha2.compareTo(a.alpha2),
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

      // Reverse alpha2 comparator places USA before HKG in All countries section
      final usaDy = tester.getTopLeft(find.text('T:USA')).dy;
      final hkgDy = tester.getTopLeft(find.text('T:HKG')).dy;
      expect(usaDy, lessThan(hkgDy));

      // Programmatic controller mutation updates filter
      searchController.text = 'hkd';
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

    testWidgets(
        'clears text when initialSelection becomes null, skips disabled entries on Enter, and supports enableSearch with searchCallback',
        (tester) async {
      Country? selected;
      var searchCallbackCalled = false;

      Widget buildMenu({
        Country? initialSelection,
        bool enableFilter = true,
      }) {
        return MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: CountryDropdownMenu(
              selectableCountries: const [Countries.hkg, Countries.jpn],
              initialSelection: initialSelection,
              enableFilter: enableFilter,
              enableSearch: true,
              searchCallback: (entries, query) {
                searchCallbackCalled = true;
                return entries.indexWhere(
                  (e) => e.label.toLowerCase().contains(query.toLowerCase()),
                );
              },
              entryBuilder: (context, country) => DropdownMenuEntry<Country>(
                value: country,
                label: country.isoShortName,
                enabled: country.alpha2 != Countries.hkg.alpha2,
              ),
              onSelected: (value) => selected = value,
            ),
          ),
        );
      }

      await tester.pumpWidget(buildMenu(initialSelection: Countries.jpn));
      expect(find.text('Japan'), findsOneWidget);

      // Clearing initialSelection clears text field
      await tester.pumpWidget(buildMenu(initialSelection: null));
      await tester.pump();
      expect(find.text('Japan'), findsNothing);

      // ArrowDown skips disabled Hong Kong and highlights Japan; Enter selects Japan
      await tester.tap(find.byType(TextField));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(selected, Countries.jpn);

      // enableFilter: false + enableSearch: true allows typing and invokes searchCallback
      await tester.pumpWidget(
        buildMenu(initialSelection: null, enableFilter: false),
      );
      await tester.enterText(find.byType(TextField), 'jap');
      await tester.pump();
      expect(searchCallbackCalled, isTrue);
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

    testWidgets(
        'handles formatted paste, NANP typing without hijack, callback order, and Form.reset()',
        (tester) async {
      final formKey = GlobalKey<FormState>();
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      String? textSeenInCountryCallback;
      CountryPhoneNumber? phone;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: Form(
              key: formKey,
              child: CountryPhoneNumberField(
                controller: controller,
                initialCountry: Countries.usa,
                validateLength: true,
                onCountryChanged: (_) =>
                    textSeenInCountryCallback = controller.text,
                onChanged: (value) => phone = value,
              ),
            ),
          ),
        ),
      );

      // Formatted paste +(852) 9123 4567 strips cleanly without corrupting digits
      await tester.enterText(find.byType(TextFormField), '+(852) 9123 4567');
      await tester.pump();
      expect(phone?.country, Countries.hkg);
      expect(controller.text, '9123 4567');
      expect(textSeenInCountryCallback, '9123 4567');
      expect(phone?.e164, '+85291234567');

      // Typing +12 (start of Bahamas +1 242) must not hijack to USA prematurely
      await tester.enterText(find.byType(TextFormField), '+12');
      await tester.pump();
      expect(phone?.country, Countries.hkg);
      expect(controller.text, '+12');

      // Completing +1 242 555 0100 detects Bahamas
      await tester.enterText(find.byType(TextFormField), '+1 242 555 0100');
      await tester.pump();
      expect(phone?.country, Countries.bhs);
      expect(controller.text, '242 555 0100');

      // Form.reset() restores initial country back to USA (+1)
      formKey.currentState!.reset();
      await tester.pump();
      expect(find.text('+1'), findsOneWidget);
    });
  });

  group('CountryPostalCodeField', () {
    testWidgets('validates postal format, uppercases, and hides when optional',
        (tester) async {
      final formKey = GlobalKey<FormState>();
      String? lastValue;
      String? savedValue;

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

      // Switching from USA (error) to HKG clears stale error and supports decoration.helper
      Country activeCountry = Countries.usa;
      late StateSetter setLocalState;
      final switchFormKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                setLocalState = setState;
                return Form(
                  key: switchFormKey,
                  child: CountryPostalCodeField(
                    country: activeCountry,
                    decoration: const InputDecoration(
                      labelText: 'Postal code',
                      helper: Text('Custom helper widget'),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );

      expect(switchFormKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Postal code is required'), findsOneWidget);

      setLocalState(() => activeCountry = Countries.hkg);
      await tester.pumpAndSettle();
      expect(find.text('Postal code is required'), findsNothing);
      expect(find.text('Custom helper widget'), findsOneWidget);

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

      // Hide when country doesn't use postal codes (Hong Kong) and clear onSaved
      final hiddenFormKey = GlobalKey<FormState>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: hiddenFormKey,
              child: CountryPostalCodeField(
                country: Countries.hkg,
                hideWhenNotRequired: true,
                onSaved: (v) => savedValue = v,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(TextFormField), findsNothing);
      hiddenFormKey.currentState!.save();
      expect(savedValue, '');
    });
  });

  group('CountryMultiPicker edge cases', () {
    testWidgets(
        'prunes excluded initial selections so maxSelections does not lock and ignores duplicates',
        (tester) async {
      List<Country>? lastSelection;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: CountryMultiPicker(
              selectableCountries: const [
                Countries.hkg,
                Countries.hkg,
                Countries.jpn,
              ],
              excludedCountries: const [Countries.usa],
              initialSelectedCountries: const [Countries.usa],
              maxSelections: 1,
              onSelectionChanged: (selected) => lastSelection = selected,
            ),
          ),
        ),
      );

      // Excluded USA is pruned -> 0 / 1 selected, and Japan is selectable!
      expect(find.text('0 / 1 selected'), findsOneWidget);
      await tester.tap(find.text('Japan'));
      await tester.pump();
      expect(find.text('1 / 1 selected'), findsOneWidget);
      expect(lastSelection, [Countries.jpn]);
      expect(() => lastSelection!.add(Countries.hkg), throwsUnsupportedError);
    });
  });

  group('CountryWidgetTheme', () {
    testWidgets(
        'propagates theme defaults across widgets and supports equality & lerp',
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
      final themeACopy = CountryWidgetTheme(
        favoriteCountries: [Countries.jpn],
        excludedCountries: [Countries.usa],
        emptyResultsText: 'Custom empty from theme',
        invalidPhoneLengthMessage: 'Bad phone length from theme',
        postalCodeRequiredMessage: 'ZIP needed from theme',
        flagSize: 20,
      );
      expect(themeA, equals(themeACopy));
      expect(themeA.hashCode, equals(themeACopy.hashCode));

      final themeB = themeA.copyWith(flagSize: 30);
      expect(themeA.lerp(themeB, 0.5).flagSize, closeTo(25, 0.001));
      // Lerping with null flagSize must not shrink to 0
      const themeNullSize = CountryWidgetTheme();
      expect(themeNullSize.lerp(themeA, 0.25).flagSize, isNull);
      expect(themeNullSize.lerp(themeA, 0.75).flagSize, 20);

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

    testWidgets(
        'CountryFlag supports non-uniform border in vector plain mode without assertion',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CountryFlag(
              country: Countries.jpn,
              border: const Border(bottom: BorderSide(color: Colors.red)),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Second-pass regressions', () {
    testWidgets(
      'CountryDropdownMenu desktop mouse click selects item, trailing button toggles cleanly, Enter selects top filtered match, and outside tap unfocuses when closed',
      (tester) async {
        Country? selected;
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en', 'US'),
            home: Scaffold(
              body: Column(
                children: [
                  CountryDropdownMenu(
                    focusNode: focusNode,
                    selectableCountries: const [
                      Countries.hkg,
                      Countries.jpn,
                      Countries.usa,
                    ],
                    onSelected: (value) => selected = value,
                  ),
                  const SizedBox(height: 120, child: Center(child: Text('Outside'))),
                ],
              ),
            ),
          ),
        );

        // Open via trailing toggle button
        await tester.tap(
          find.byIcon(Icons.arrow_drop_down),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(find.text('Japan'), findsOneWidget);

        // Click menu item with desktop mouse pointer (must not close on PointerDown before onTap)
        await tester.tap(
          find.text('Japan'),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(selected, Countries.jpn);

        // Open and close via trailing toggle button without double-toggling
        await tester.tap(
          find.byIcon(Icons.arrow_drop_down),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.arrow_drop_up), findsOneWidget);

        await tester.tap(
          find.byIcon(Icons.arrow_drop_up),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.arrow_drop_down), findsOneWidget);

        // Clicking outside while menu is closed must unfocus the focused TextField
        expect(focusNode.hasFocus, isTrue);
        await tester.tap(
          find.text('Outside'),
          kind: PointerDeviceKind.mouse,
        );
        await tester.pump();
        expect(focusNode.hasFocus, isFalse);

        // Default enableFilter + enableSearch highlights top match for Enter
        await tester.enterText(find.byType(TextField), 'hong');
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(selected, Countries.hkg);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );

    testWidgets(
        'modal bottom sheets opened from dark AppBar do not leak white IconTheme into sheet surface',
        (tester) async {
      List<Country>? multiResult;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(useMaterial3: true),
          locale: const Locale('en', 'US'),
          home: Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              actions: [
                Builder(
                  builder: (context) => IconButton(
                    icon: const Icon(Icons.public),
                    onPressed: () async {
                      multiResult = await showCountryMultiPickerBottomSheet(
                        context: context,
                        selectableCountries: const [Countries.hkg, Countries.jpn],
                        title: 'Pick',
                      );
                    },
                  ),
                ),
              ],
            ),
            body: const SizedBox.shrink(),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.public));
      await tester.pumpAndSettle();

      // Search icon inside the light sheet must NOT inherit white AppBar IconTheme
      final searchIconContext = tester.element(find.byIcon(Icons.search));
      expect(IconTheme.of(searchIconContext).color, isNot(Colors.white));

      await tester.tap(find.text('Japan'));
      await tester.pump();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(multiResult, [Countries.jpn]);
    });

    testWidgets(
        'CountryFlag circle handles non-square dimensions and multi-color non-uniform border without throwing',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Row(
              children: [
                CountryFlag(
                  country: Countries.jpn,
                  shape: CountryFlagShape.circle,
                  width: 48,
                  height: 24,
                  border: Border(
                    top: BorderSide(color: Colors.red, width: 2),
                    bottom: BorderSide(color: Colors.blue, width: 2),
                  ),
                ),
                CountryFlag(
                  country: Countries.usa,
                  displayMode: CountryFlagDisplayMode.alpha2Badge,
                  shape: CountryFlagShape.circle,
                  border: Border(
                    bottom: BorderSide(color: Colors.blue, width: 2),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final containers = tester
          .widgetList<Container>(find.byType(Container))
          .where((c) => c.decoration is BoxDecoration)
          .toList();
      final badgeDecoration = containers.last.decoration! as BoxDecoration;
      expect(
        badgeDecoration.border,
        Border.all(color: Colors.blue, width: 2),
      );
    });

    testWidgets(
        'CountryDropdownButton detects in-place List mutations on excludedCountries',
        (tester) async {
      final excluded = <Country>[];
      late StateSetter setLocalState;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                setLocalState = setState;
                return CountryDropdownButton(
                  selectableCountries: const [Countries.hkg, Countries.jpn],
                  excludedCountries: excluded,
                  initialCountry: Countries.hkg,
                  onChanged: (_) {},
                  itemBuilder: (context, country) => Text(country.alpha2),
                );
              },
            ),
          ),
        ),
      );

      expect(find.text('HK'), findsOneWidget);
      setLocalState(() => excluded.add(Countries.hkg));
      await tester.pump();
      expect(find.text('HK'), findsNothing);
    });

    testWidgets(
        'CountryPickerFormField clears stale validation error when initialValue updates',
        (tester) async {
      final formKey = GlobalKey<FormState>();
      Country? value;
      late StateSetter setLocalState;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                setLocalState = setState;
                return Form(
                  key: formKey,
                  child: CountryPickerFormField(
                    initialValue: value,
                    validator: (c) => c == null ? 'Required country' : null,
                  ),
                );
              },
            ),
          ),
        ),
      );

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Required country'), findsOneWidget);

      setLocalState(() => value = Countries.jpn);
      await tester.pumpAndSettle();
      expect(find.text('Required country'), findsNothing);
      expect(find.text('Japan'), findsOneWidget);
    });

    testWidgets(
        'CountryPhoneNumberField (+852) paste has no error flash under onUserInteraction and empty country change does not prematurely error',
        (tester) async {
      final controller = TextEditingController();
      final countryController = ValueNotifier<Country>(Countries.usa);
      addTearDown(() {
        controller.dispose();
        countryController.dispose();
      });

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en', 'US'),
          home: Scaffold(
            body: Form(
              child: CountryPhoneNumberField(
                controller: controller,
                countryController: countryController,
                validateLength: true,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (p) => (p == null || p.isEmpty) ? 'Phone required' : null,
              ),
            ),
          ),
        ),
      );

      // Changing country before typing must NOT show required error
      countryController.value = Countries.gbr;
      await tester.pumpAndSettle();
      expect(find.text('Phone required'), findsNothing);

      // Pasting (+852) 9123 4567 must switch to HK with zero error even on frame 1
      await tester.enterText(find.byType(TextFormField), '(+852) 9123 4567');
      await tester.pump();
      expect(find.text('Invalid phone number length'), findsNothing);
      expect(find.text('+852'), findsOneWidget);
      expect(controller.text, '9123 4567');
    });

    testWidgets(
        'CountryPostalCodeField onUserInteraction does not flag untouched empty field on country change',
        (tester) async {
      Country activeCountry = Countries.usa;
      late StateSetter setLocalState;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                setLocalState = setState;
                return Form(
                  child: CountryPostalCodeField(
                    country: activeCountry,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                  ),
                );
              },
            ),
          ),
        ),
      );

      setLocalState(() => activeCountry = Countries.gbr);
      await tester.pumpAndSettle();
      expect(find.text('Postal code is required'), findsNothing);
    });
  });
}
