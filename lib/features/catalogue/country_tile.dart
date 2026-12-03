import 'package:flutter/material.dart';

import '../../core/routes.dart';
import 'country.dart';

class CountryTile extends StatelessWidget {
  const CountryTile(this.country, {super.key});
  final Country country;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      title: Text(
        '${country.flag}   ${country.name}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(country.capital ?? country.region),
      trailing: const Icon(Icons.chevron_right),
      onTap: () =>
          Navigator.pushNamed(context, Routes.detail, arguments: country),
    ),
  );
}
