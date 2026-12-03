import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../catalogue/catalogue_model.dart';
import 'auth_model.dart';
import 'photo_panel.dart';
import 'settings_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsModel>();
    final auth = context.watch<AuthModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & settings')),
      body: ListView(
        children: [
          const PhotoPanel(),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: s.dark,
            onChanged: s.setDark,
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<String>(
              initialValue: s.region,
              decoration: const InputDecoration(labelText: 'Default region'),
              items: [
                for (final r in SettingsModel.regions)
                  DropdownMenuItem(value: r, child: Text(r)),
              ],
              onChanged: (r) async {
                if (r == null) return;
                final catalogue = context.read<CatalogueModel>();
                await s.setRegion(r);
                if (catalogue.alive) {
                  await catalogue.load(search: '', filter: r);
                }
              },
            ),
          ),
          ListTile(
            title: const Text('About'),
            trailing: const Icon(Icons.info_outline),
            onTap: () => Navigator.pushNamed(context, Routes.about),
          ),
          if (auth.error case final error?) Text(error.message),
          ListTile(
            title: const Text('Sign out'),
            enabled: !auth.busy,
            trailing: auth.busy
                ? const CircularProgressIndicator()
                : const Icon(Icons.logout),
            onTap: auth.logout,
          ),
        ],
      ),
    );
  }
}
