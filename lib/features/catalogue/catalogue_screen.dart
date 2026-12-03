import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/widgets/resource_list_view.dart';
import '../trips/trip_badge.dart';
import 'catalogue_model.dart';
import 'country_results.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});
  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  final query = TextEditingController();
  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  Future<void> search() =>
      context.read<CatalogueModel>().load(search: query.text);
  @override
  Widget build(BuildContext context) {
    final model = context.watch<CatalogueModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Atlas Trips'),
        actions: [
          const TripBadge(),
          IconButton(
            tooltip: 'Settings',
            onPressed: () async {
              await Navigator.pushNamed(context, Routes.settings);
              if (context.mounted) query.text = model.query;
            },
            icon: const Icon(Icons.tune),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Country atlas',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                Text(
                  model.query.isEmpty
                      ? 'Explore ${model.region}'
                      : 'Worldwide results for “${model.query}”',
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: query,
                  maxLength: 60,
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: 'Search countries worldwide',
                    suffixIcon: IconButton(
                      tooltip: 'Search',
                      onPressed: model.loading ? null : search,
                      icon: const Icon(Icons.search),
                    ),
                  ),
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => search(),
                ),
              ],
            ),
          ),
          if (model.stale && !model.loading && model.error == null)
            MaterialBanner(
              content: const Text('Saved countries · offline'),
              actions: [
                TextButton(onPressed: model.load, child: const Text('Retry')),
              ],
            ),
          Expanded(
            child: ResourceListView(
              loading: model.loading,
              error: model.error,
              empty: model.items.isEmpty,
              emptyText: 'No countries matched this search.',
              actionText: 'Browse ${model.region}',
              onEmpty: () {
                query.clear();
                model.load(search: '');
              },
              retry: model.load,
              data: CountryResults(model.items, reload: model.load),
            ),
          ),
        ],
      ),
    );
  }
}
