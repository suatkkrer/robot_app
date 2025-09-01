import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AddEntryResult {
  final DateTime date;
  final int minutes;
  AddEntryResult(this.date, this.minutes);
}

class AddEntrySheet extends StatefulWidget {
  const AddEntrySheet({super.key});

  @override
  State<AddEntrySheet> createState() => _AddEntrySheetState();
}

class _AddEntrySheetState extends State<AddEntrySheet> {
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();
  final _hoursController = TextEditingController();
  final _dateFormat = DateFormat('dd/MM/yyyy');

  @override
  void dispose() {
    _dateController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
        padding: EdgeInsets.only(bottom: viewInsets),
        child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
                key: _formKey,
                child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                    Text('Add Data', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _dateController,
                  decoration: const InputDecoration(
                    labelText: 'Date (dd/MM/yyyy)',
                    hintText: 'e.g., 21/10/2025',
                  ),
                  validator: (v) {
                    try {
                      _dateFormat.parseStrict((v ?? '').trim());
                      return null;
                    } catch (_) {
                      return 'Enter a valid date as dd/MM/yyyy';
                    }
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _hoursController,
                  decoration: const InputDecoration(
                    labelText: 'Minutes',
                    hintText: 'e.g., 360',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: false),
                  validator: (v) {
                    final num? n = num.tryParse((v ?? '').trim());
                    if (n == null) return 'Enter a number';
                    if (n < 0) return 'Must be greater than 0';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            final date = _dateFormat.parseStrict(_dateController.text.trim());
                            final minutes = int.parse(_hoursController.text.trim());
                            Navigator.of(context).pop(AddEntryResult(date, minutes));
                          }
                        },
                        child: const Text('Save'),
                      ),
                      const SizedBox(height: 8),
                    ],
                ),
            ),
        ),
    );
  }
}