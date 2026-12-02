import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/formatters.dart';
import '../../transactions/providers.dart';
import '../data/budget_repository.dart';
import '../domain/budget_status.dart';
import '../providers.dart';

const _green = Color(0xFF2E7D32);
const _yellow = Color(0xFFF57F17);
const _red = Color(0xFFC62828);

Color _levelColor(BudgetLevel l) => switch (l) {
      BudgetLevel.green => _green,
      BudgetLevel.yellow => _yellow,
      BudgetLevel.red => _red,
      BudgetLevel.none => Colors.grey,
    };

class BudgetsScreen extends ConsumerStatefulWidget {
  const BudgetsScreen({super.key});

  @override
  ConsumerState<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends ConsumerState<BudgetsScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _month = DateTime(n.year, n.month);
  }

  void _shift(int delta) =>
      setState(() => _month = DateTime(_month.year, _month.month + delta));

  @override
  Widget build(BuildContext context) {
    final cats = ref.watch(categoriesProvider).value;
    final budgets = ref.watch(budgetsOfMonthProvider(monthKey(_month))).value;
    final expenses = ref.watch(monthExpensesProvider(_month)).value;

    final Widget body;
    if (cats == null || budgets == null || expenses == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      final items = buildBudgetStatuses(
        categories: cats,
        budgets: budgets,
        expenses: expenses,
      );
      body = ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: items.length,
        itemBuilder: (_, i) => _BudgetCard(status: items[i], month: _month),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Presupuestos')),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => _shift(-1),
              ),
              Text(monthLabel(_month),
                  style: Theme.of(context).textTheme.titleMedium),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () => _shift(1),
              ),
            ],
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _BudgetCard extends ConsumerWidget {
  const _BudgetCard({required this.status, required this.month});
  final BudgetStatus status;
  final DateTime month;

  Future<void> _editLimit(BuildContext context, WidgetRef ref) async {
    final controller =
        TextEditingController(text: status.limit?.toString() ?? '');
    final repo = ref.read(budgetRepositoryProvider);

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Presupuesto de ${status.category.name}'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(9),
          ],
          decoration: const InputDecoration(
              labelText: 'Límite mensual (COP)', prefixText: '\$ '),
        ),
        actions: [
          if (status.budget != null)
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'quitar'),
              child: const Text('Quitar'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (result == null) return;
    if (result == 'quitar') {
      await repo.remove(status.budget!.id);
      return;
    }
    final limit = int.tryParse(result);
    if (limit == null || limit <= 0) return;
    await repo.setLimit(
      categoryId: status.category.id,
      month: monthKey(month),
      limit: limit,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = status;
    final color = _levelColor(s.level);

    final String message;
    if (s.limit == null) {
      message = s.spent > 0
          ? 'Gastado ${formatCOP(s.spent)} · sin presupuesto'
          : 'Toca para definir un presupuesto';
    } else if (s.remaining >= 0) {
      message =
          'Te quedan ${formatCOP(s.remaining)} de ${formatCOP(s.limit!)}';
    } else {
      message = 'Te pasaste por ${formatCOP(-s.remaining)} '
          '(límite ${formatCOP(s.limit!)})';
    }

    return Card(
      child: InkWell(
        onTap: () => _editLimit(context, ref),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(s.category.icon, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(s.category.name,
                        style: Theme.of(context).textTheme.titleMedium),
                  ),
                  if (s.limit != null)
                    Text(
                      '${(s.progress * 100).round()} %',
                      style:
                          TextStyle(color: color, fontWeight: FontWeight.bold),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value:
                    s.limit == null ? 0 : s.progress.clamp(0.0, 1.0).toDouble(),
                color: color,
                backgroundColor: color.withValues(alpha: 0.15),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 8),
              Text(message),
            ],
          ),
        ),
      ),
    );
  }
}