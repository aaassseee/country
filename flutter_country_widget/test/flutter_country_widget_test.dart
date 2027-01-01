import 'package:flutter/material.dart';
import 'package:flutter_country_widget/flutter_country_widget.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
}
