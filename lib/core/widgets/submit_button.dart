import 'package:flutter/material.dart';

class SubmitButton extends StatelessWidget {
  const SubmitButton({
    super.key,
    required this.busy,
    required this.submit,
    required this.label,
  });
  final bool busy;
  final VoidCallback submit;
  final String label;
  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: busy ? null : submit,
    child: busy
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(label),
  );
}
