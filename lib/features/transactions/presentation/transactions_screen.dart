import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/database/tables.dart';
import '../../../core/utils/formatters.dart';
import '../data/transaction_repository.dart';
import '../providers.dart';
import 'transaction_form_sheet.dart';

const _green = Color(0xFF2E7D32);
const _red = Color(0xFFC62828);

class TransactionsScreen extends ConsumerWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(txFilterProvider);
    final notifier = ref.read(txFilterProvider.notifier);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final txs = ref.watch(filteredTransactionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Transacciones')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showTransactionForm(context),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => notifier.shiftMonth(-1),
              ),
              Text(monthLabel(filter.month),
                  style: Theme.of(context).textTheme.titleMedium),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () => notifier.shiftMonth(1),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Todo'),
                selected: filter.type == null,
                onSelected: (_) => notifier.setType(null),
              ),
              ChoiceChip(
                label: const Text('Gastos'),
                selected: filter.type == TransactionType.expense,
                onSelected: (_) => notifier.setType(TransactionType.expense),
              ),
              ChoiceChip(
                label: const Text('Ingresos'),
                selected: filter.type == TransactionType.income,
                onSelected: (_) => notifier.setType(TransactionType.income),
              ),
            ],
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                for (final c in categories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('${c.icon} ${c.name}'),
                      selected: filter.categoryId == c.id,
                      onSelected: (s) => notifier.setCategory(s ? c.id : null),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: txs.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (list) => _TransactionList(list: list),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionList extends ConsumerWidget {
  const _TransactionList({required this.list});
  final List<TransactionWithCategory> list;

  int _sum(TransactionType type) => list
      .where((e) => e.tx.type == type)
      .fold<int>(0, (s, e) => s + e.tx.amount);

  Future<bool> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar transacción'),
        content: const Text('Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final income = _sum(TransactionType.income);
    final expense = _sum(TransactionType.expense);

    return Column(
      children: [
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _Total('Ingresos', income, _green),
                _Total('Gastos', expense, _red),
                _Total('Balance', income - expense,
                    income - expense >= 0 ? _green : _red),
              ],
            ),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const Center(child: Text('No hay transacciones en este período'))
              : ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final item = list[i];
                    final isIncome = item.tx.type == TransactionType.income;
                    final color = Color(item.category.color);
                    return Dismissible(
                      key: ValueKey(item.tx.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: _red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      confirmDismiss: (_) => _confirmDelete(context),
                      onDismissed: (_) => ref
                          .read(transactionRepositoryProvider)
                          .remove(item.tx.id),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: color.withValues(alpha: 0.2),
                          child: Text(item.category.icon),
                        ),
                        title: Text(item.category.name),
                        subtitle: Text(
                          [
                            DateFormat('dd/MM/yyyy').format(item.tx.date),
                            if (item.tx.note != null) item.tx.note!,
                          ].join(' · '),
                        ),
                        trailing: Text(
                          '${isIncome ? '+' : '-'}${formatCOP(item.tx.amount)}',
                          style: TextStyle(
                            color: isIncome ? _green : _red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onTap: () => showTransactionForm(context, existing: item),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total(this.label, this.amount, this.color);
  final String label;
  final int amount;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          Text(formatCOP(amount),
              style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        ],
      );
}