import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trips_model.dart';

class TripForm extends StatefulWidget {
  const TripForm(this.initial, {super.key});
  final Trip initial;
  @override
  State<TripForm> createState() => _TripFormState();
}

class _TripFormState extends State<TripForm> {
  final form = GlobalKey<FormState>();
  late final days = TextEditingController(text: '${widget.initial.days}'),
      budget = TextEditingController(text: '${widget.initial.budget}'),
      notes = TextEditingController(text: widget.initial.notes),
      dateText = TextEditingController(text: widget.initial.dateLabel);
  late DateTime date = widget.initial.date;
  late String status = widget.initial.status;
  bool dirty = false, saving = false, leaving = false, asking = false;
  void touch() {
    if (!dirty) setState(() => dirty = true);
  }

  @override
  void dispose() {
    for (final c in [days, budget, notes, dateText]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> pick() async {
    final value = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
    );
    if (value != null && mounted) {
      setState(() {
        date = value;
        dateText.text = Trip.isoDay(value);
        dirty = true;
      });
    }
  }

  void finish([Trip? value]) {
    setState(() => leaving = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.pop(context, value);
    });
  }

  Future<void> back(bool popped, Trip? result) async {
    if (popped || saving || leaving || asking) return;
    asking = true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard changes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    asking = false;
    if (mounted && discard == true) finish();
  }

  Future<void> save() async {
    if (saving || form.currentState?.validate() != true) return;
    setState(() => saving = true);
    try {
      final v = await context.read<TripsModel>().save(
        widget.initial.copyWith(
          date: date,
          days: int.parse(days.text),
          budget: double.parse(budget.text),
          status: status,
          notes: notes.text.trim(),
        ),
      );
      if (mounted && v != null) finish(v);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted && !leaving) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope<Trip>(
    canPop: leaving || (!dirty && !saving),
    onPopInvokedWithResult: back,
    child: Scaffold(
      appBar: AppBar(
        title: Text(widget.initial.id == null ? 'Plan a trip' : 'Edit trip'),
      ),
      body: Form(
        key: form,
        onChanged: touch,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              widget.initial.country,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: dateText,
              enabled: !saving,
              readOnly: true,
              onTap: pick,
              decoration: const InputDecoration(
                labelText: 'Departure date',
                suffixIcon: Icon(Icons.calendar_month),
              ),
            ),
            TextFormField(
              controller: days,
              enabled: !saving,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              decoration: const InputDecoration(labelText: 'Days'),
              validator: (s) {
                final n = int.tryParse(s ?? '');
                return n != null && n >= 1 && n <= 365
                    ? null
                    : 'Enter 1–365 days';
              },
            ),
            TextFormField(
              controller: budget,
              enabled: !saving,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: TextInputAction.next,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              decoration: const InputDecoration(labelText: 'Budget (USD)'),
              validator: (s) {
                final n = double.tryParse(s ?? '');
                return n != null && n.isFinite && n >= 0
                    ? null
                    : 'Enter a non-negative amount';
              },
            ),
            DropdownButtonFormField<String>(
              initialValue: status,
              decoration: const InputDecoration(labelText: 'Trip status'),
              items: [
                for (final s in Trip.statuses)
                  DropdownMenuItem(value: s, child: Text(s)),
              ],
              onChanged: saving
                  ? null
                  : (v) {
                      if (v != null) {
                        setState(() {
                          status = v;
                          dirty = true;
                        });
                      }
                    },
            ),
            TextFormField(
              controller: notes,
              enabled: !saving,
              maxLength: 500,
              maxLines: 2,
              textInputAction: TextInputAction.done,
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
            FilledButton(
              onPressed: saving ? null : save,
              child: saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save trip'),
            ),
          ],
        ),
      ),
    ),
  );
}
