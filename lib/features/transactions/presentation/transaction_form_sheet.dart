import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/database/tables.dart';
import '../data/transaction_repository.dart';
import '../providers.dart';

Future<void> showTransactionForm(
  BuildContext context, {
  TransactionWithCategory? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => TransactionFormSheet(existing: existing),
  );
}

class TransactionFormSheet extends ConsumerStatefulWidget {
  const TransactionFormSheet({super.key, this.existing});
  final TransactionWithCategory? existing;

  @override
  ConsumerState<TransactionFormSheet> createState() =>
      _TransactionFormSheetState();
}

class _TransactionFormSheetState extends ConsumerState<TransactionFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _note;
  late TransactionType _type;
  late DateTime _date;
  int? _categoryId;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing?.tx;
    _amount = TextEditingController(text: e?.amount.toString() ?? '');
    _note = TextEditingController(text: e?.note ?? '');
    _type = e?.type ?? TransactionType.expense;
    _categoryId = e?.categoryId;
    _date = e?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoryId == null) {
      setState(() => _error = 'Elige una categoría');
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final repo = ref.read(transactionRepositoryProvider);
    final amount = int.parse(_amount.text);
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    final existing = widget.existing?.tx;

    if (existing == null) {
      await repo.add(
        amount: amount,
        type: _type,
        categoryId: _categoryId!,
        date: _date,
        note: note,
      );
    } else {
      await repo.edit(
        existing.id,
        amount: amount,
        type: _type,
        categoryId: _categoryId!,
        date: _date,
        note: note,
      );
    }
    navigator.pop();
    messenger.showSnackBar(const SnackBar(content: Text('Registrado')));
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(categoriesProvider).value ?? const [];
    final isIncome = _type == TransactionType.income;
    // "Ingresos" es la categoría de los ingresos; los gastos usan las demás.
    final categories =
        all.where((c) => (c.name == 'Ingresos') == isIncome).toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.existing == null
                    ? 'Nueva transacción'
                    : 'Editar transacción',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              SegmentedButton<TransactionType>(
                segments: const [
                  ButtonSegment(
                      value: TransactionType.expense, label: Text('Gasto')),
                  ButtonSegment(
                      value: TransactionType.income, label: Text('Ingreso')),
                ],
                selected: {_type},
                onSelectionChanged: (s) => setState(() {
                  _type = s.first;
                  _error = null;
                  final incomeId = all
                      .where((c) => c.name == 'Ingresos')
                      .map((c) => c.id)
                      .firstOrNull;
                  _categoryId =
                      _type == TransactionType.income ? incomeId : null;
                }),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amount,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(9),
                ],
                decoration: const InputDecoration(
                    labelText: 'Monto (COP)', prefixText: '\$ '),
                validator: (v) {
                  final n = int.tryParse(v ?? '');
                  return (n == null || n <= 0)
                      ? 'El monto debe ser mayor a 0'
                      : null;
                },
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in categories)
                    ChoiceChip(
                      label: Text('${c.icon} ${c.name}'),
                      selected: _categoryId == c.id,
                      onSelected: (_) => setState(() {
                        _categoryId = c.id;
                        _error = null;
                      }),
                    ),
                ],
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_error!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error)),
                ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today),
                label: Text(DateFormat('dd/MM/yyyy').format(_date)),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _note,
                maxLength: 120,
                decoration:
                    const InputDecoration(labelText: 'Nota (opcional)'),
              ),
              const SizedBox(height: 8),
              FilledButton(onPressed: _save, child: const Text('Guardar')),
            ],
          ),
        ),
      ),
    );
  }
}