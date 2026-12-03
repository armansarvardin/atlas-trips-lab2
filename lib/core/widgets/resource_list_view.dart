import 'package:flutter/material.dart';

import '../api/api_exception.dart';

class ResourceListView extends StatelessWidget {
  const ResourceListView({
    super.key,
    required this.loading,
    required this.error,
    required this.empty,
    required this.emptyText,
    required this.actionText,
    required this.onEmpty,
    required this.retry,
    required this.data,
  });
  final bool loading, empty;
  final ApiException? error;
  final String emptyText, actionText;
  final VoidCallback retry, onEmpty;
  final Widget data;
  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error == null && !empty) return data;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              error == null ? Icons.explore_outlined : Icons.cloud_off_outlined,
              size: 40,
            ),
            const SizedBox(height: 12),
            Text(error?.message ?? emptyText, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: error == null ? onEmpty : retry,
              child: Text(error == null ? actionText : 'Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
