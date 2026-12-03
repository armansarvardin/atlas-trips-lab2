import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/widgets/resource_list_view.dart';
import '../trips/trip_badge.dart';
import 'catalogue_model.dart';
import 'country_results.dart';

part 'catalogue_screen_state.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});
  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}
