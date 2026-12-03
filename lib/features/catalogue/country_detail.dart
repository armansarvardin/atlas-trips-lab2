import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/routes.dart';
import '../trips/trip.dart';
import 'country.dart';

class CountryDetail extends StatelessWidget {
  const CountryDetail(this.country, {super.key});
  final Country country;
  Future<void> _open(BuildContext context) async {
    final uri = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': country.name,
    });
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } on PlatformException catch (_) {
      if (!context.mounted) return;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No app could open the map.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Country details')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(country.flag, style: const TextStyle(fontSize: 58)),
        Text(country.name, style: Theme.of(context).textTheme.headlineLarge),
        for (final (label, value) in [
          ('Region', country.region),
          ('Capital', country.capital ?? 'Unknown'),
          ('ISO code', country.code),
          ('Population', '${country.population}'),
          (
            'Currency',
            [
              country.currency?.name,
              country.currency?.code,
            ].nonNulls.join(' · '),
          ),
        ])
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(label),
            subtitle: Text(value.isEmpty ? 'Unknown' : value),
          ),
        FilledButton.icon(
          onPressed: () async {
            final result = await Navigator.pushNamed<Trip>(
              context,
              Routes.form,
              arguments: country,
            );
            if (context.mounted && result != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Saved trip to ${result.country}')),
              );
            }
          },
          icon: const Icon(Icons.add),
          label: const Text('Add to my trips'),
        ),
        TextButton(
          onPressed: () => _open(context),
          child: const Text('Open map'),
        ),
      ],
    ),
  );
}
