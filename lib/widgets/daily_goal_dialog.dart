import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Opens a dialog to configure the daily page reading goal.
Future<int?> showDailyGoalDialog({
  required BuildContext context,
  required int initialGoal,
}) async {
  return showDialog<int>(
    context: context,
    builder: (dialogContext) => _DailyGoalDialog(initialGoal: initialGoal),
  );
}

class _DailyGoalDialog extends StatefulWidget {
  const _DailyGoalDialog({required this.initialGoal});

  final int initialGoal;

  @override
  State<_DailyGoalDialog> createState() => _DailyGoalDialogState();
}

class _DailyGoalDialogState extends State<_DailyGoalDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialGoal.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final parsed = int.parse(_controller.text.trim());
    Navigator.of(context).pop(parsed);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Daily Page Goal'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Pages per day',
            hintText: 'e.g. 20',
          ),
          validator: (value) {
            final parsed = int.tryParse(value?.trim() ?? '');
            if (parsed == null || parsed < 1) {
              return 'Enter at least 1 page';
            }
            if (parsed > 10000) {
              return 'Enter 10,000 or fewer pages';
            }
            return null;
          },
          onFieldSubmitted: (_) => _submit(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    );
  }
}
