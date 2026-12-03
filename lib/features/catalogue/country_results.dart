import 'package:flutter/material.dart';

import 'country.dart';
import 'country_tile.dart';

class CountryResults extends StatelessWidget {
  const CountryResults(this.countries, {super.key, required this.reload});
  final List<Country> countries;
  final Future<void> Function() reload;
  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: reload,
    child: LayoutBuilder(
      builder: (context, box) {
        const physics = AlwaysScrollableScrollPhysics();
        const padding = EdgeInsets.fromLTRB(16, 4, 16, 24);
        if (box.maxWidth >= 600) {
          return GridView.builder(
            physics: physics,
            padding: padding,
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 360,
              mainAxisExtent: 104,
            ),
            itemCount: countries.length,
            itemBuilder: (_, i) => CountryTile(countries[i]),
          );
        }
        return ListView.builder(
          physics: physics,
          padding: padding,
          itemCount: countries.length,
          itemBuilder: (_, i) => CountryTile(countries[i]),
        );
      },
    ),
  );
}
