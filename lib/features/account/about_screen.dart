import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});
  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final info = PackageInfo.fromPlatform();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About')),
    body: ListView(
      children: [
        FutureBuilder(
          future: info,
          builder: (_, s) => ListTile(
            title: const Text('Atlas Trips'),
            subtitle: Text(
              s.hasError
                  ? 'Version unavailable'
                  : s.data == null
                  ? 'Reading version…'
                  : '${s.data!.version} (${s.data!.buildNumber})',
            ),
          ),
        ),
        const ListTile(
          title: Text('Build mode'),
          subtitle: Text(
            kReleaseMode
                ? 'release'
                : kProfileMode
                ? 'profile'
                : 'debug',
          ),
        ),
        const ListTile(title: Text('Environment'), subtitle: Text(Env.name)),
        const ListTile(title: Text('Catalogue host'), subtitle: Text(Env.host)),
        const ListTile(
          title: Text('Trips host'),
          subtitle: Text(Env.tripsHost),
        ),
        if (Env.useFakes) const ListTile(title: Text('Offline demo')),
        ListTile(
          title: const Text('Open-source licences'),
          onTap: () =>
              showLicensePage(context: context, applicationName: 'Atlas Trips'),
        ),
      ],
    ),
  );
}
