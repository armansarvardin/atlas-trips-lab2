import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/submit_button.dart';

import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trips_model.dart';

part 'trip_form_state.dart';

class TripForm extends StatefulWidget {
  const TripForm(this.initial, {super.key});
  final Trip initial;
  @override
  State<TripForm> createState() => _TripFormState();
}
