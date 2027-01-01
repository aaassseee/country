import 'package:flutter/material.dart';
import 'package:flutter_country_widget/flutter_country_widget.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'flutter_country_widget Demo',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
        extensions: const [
          CountryWidgetTheme(
            favoriteCountries: [
              Countries.usa,
              Countries.gbr,
              Countries.hkg,
              Countries.jpn,
            ],
            flagShape: CountryFlagShape.roundedRectangle,
          ),
        ],
      ),
      home: const CountryExample(),
    );
  }
}

class CountryExample extends StatefulWidget {
  const CountryExample({super.key});

  @override
  State<CountryExample> createState() => _CountryExampleState();
}

class _CountryExampleState extends State<CountryExample> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCountryController = ValueNotifier<Country>(Countries.usa);
  Country _selectedCountry = Countries.usa;
  CountryPhoneNumber? _phoneNumber;
  List<Country> _shippingCountries = [Countries.usa, Countries.gbr];

  @override
  void dispose() {
    _phoneCountryController.dispose();
    super.dispose();
  }

  void _updateSelectedCountry(Country value) {
    setState(() {
      _selectedCountry = value;
      if (_phoneNumber != null) {
        _phoneNumber = _phoneNumber!.copyWith(country: value);
      }
    });
    if (_phoneCountryController.value.alpha2 != value.alpha2) {
      _phoneCountryController.value = value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('flutter_country_widget')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            CountryPickerFormField(
              initialValue: _selectedCountry,
              decoration: const InputDecoration(
                labelText: 'Country (searchable picker)',
                border: OutlineInputBorder(),
              ),
              allowClear: true,
              pickerSubtitleBuilder: (context, country) =>
                  Text('${country.alpha2} · ${country.currencyCode}'),
              validator: (value) =>
                  value == null ? 'Please select a country' : null,
              onChanged: (value) {
                if (value != null) {
                  _updateSelectedCountry(value);
                }
              },
            ),
            const SizedBox(height: 16),
            CountryPhoneNumberField(
              countryController: _phoneCountryController,
              validateLength: true,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                border: OutlineInputBorder(),
              ),
              onCountryChanged: _updateSelectedCountry,
              onChanged: (value) => setState(() => _phoneNumber = value),
            ),
            if (_phoneNumber?.e164 != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('E.164: ${_phoneNumber!.e164}'),
              ),
            const SizedBox(height: 16),
            CountryPostalCodeField(
              country: _selectedCountry,
              decoration: const InputDecoration(
                labelText: 'Postal code',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            CountryDropdownMenu(
              label: const Text('Material 3 DropdownMenu'),
              initialSelection: _selectedCountry,
              expandedInsets: EdgeInsets.zero,
              onSelected: (value) {
                if (value != null) {
                  _updateSelectedCountry(value);
                }
              },
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Text(
                  'Shipping destinations',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                TextButton(
                  onPressed: () async {
                    final picked = await showCountryMultiPickerBottomSheet(
                      context: context,
                      title: 'Select destinations',
                      initialSelectedCountries: _shippingCountries,
                    );
                    if (!mounted || picked == null) return;
                    setState(() => _shippingCountries = picked);
                  },
                  child: const Text('Edit'),
                ),
              ],
            ),
            CountryChipList(
              countries: _shippingCountries,
              maxVisibleChips: 12,
              onDeleted: (country) => setState(() {
                _shippingCountries = _shippingCountries.exclude([country]);
              }),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () {
                final valid = _formKey.currentState?.validate() ?? false;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(valid ? 'Form is valid!' : 'Fix form errors'),
                  ),
                );
              },
              child: const Text('Validate form'),
            ),
          ],
        ),
      ),
    );
  }
}
