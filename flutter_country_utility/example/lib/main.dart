import 'package:flutter/material.dart';
import 'package:flutter_country_utility/flutter_country_utility.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'flutter_country_utility Demo',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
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
  Country country = Countries.deu;
  String query = '';

  @override
  Widget build(BuildContext context) {
    final results = Countries.values
        .sortedByName(context.currentLocale)
        .prioritize(const [Countries.usa, Countries.gbr, Countries.hkg])
        .search(query, locale: context.currentLocale);

    return Scaffold(
      appBar: AppBar(title: const Text('flutter_country_utility')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${country.flagEmoji} ${context.localizedCountryName(country)} (${country.alpha2})',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text('Dial code: ${country.dialCode}'),
                    Text('Currency: ${country.currencyCode}'),
                    Text(
                      'Metric: ${country.usesMetric} · VAT: ${country.hasVat ? '${country.vatRates!.standard}%' : 'N/A'}',
                    ),
                    Text(
                      'Distance to Tokyo (JP): ${country.distanceTo(Countries.jpn).toStringAsFixed(0)} ${country.distanceUnit.wireName}',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Search country, code, dial code, or currency',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) => setState(() => query = value),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: results.length,
                itemBuilder: (context, index) {
                  final item = results[index];
                  return ListTile(
                    leading: Text(
                      item.flagEmoji,
                      style: const TextStyle(fontSize: 22),
                    ),
                    title: Text(context.localizedCountryName(item)),
                    subtitle: Text('${item.alpha2} · ${item.currencyCode}'),
                    trailing: Text(item.dialCode),
                    selected: item.alpha2 == country.alpha2,
                    onTap: () => setState(() => country = item),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
