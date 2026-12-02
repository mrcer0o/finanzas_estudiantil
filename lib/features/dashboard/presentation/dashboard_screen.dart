import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/tables.dart';
import '../../../core/utils/formatters.dart';
import '../../budgets/domain/budget_status.dart';
import '../../transactions/providers.dart';
import '../domain/month_summary.dart';
import '../providers.dart';

const _green = Color(0xFF2E7D32);
const _red = Color(0xFFC62828);

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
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
    final txs = ref.watch(monthTransactionsProvider(_month)).value;

    final Widget body;
    if (cats == null || txs == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      final summary = summarize(txs);
      // Reutiliza la suma por categoría de presupuestos (sin la de Ingresos).
      final byCategory = buildBudgetStatuses(
        categories: cats,
        budgets: const [],
        expenses:
            txs.where((e) => e.tx.type == TransactionType.expense).toList(),
      );
      body = ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _BalanceCard(summary: summary),
          const SizedBox(height: 12),
          _ExpenseBarChart(items: byCategory),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Resumen')),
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

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.summary});
  final MonthSummary summary;

  @override
  Widget build(BuildContext context) {
    final positive = summary.balance >= 0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Balance del mes',
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(
              formatCOP(summary.balance),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: positive ? _green : _red,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _Amount('Ingresos', summary.income, _green),
                _Amount('Gastos', summary.expense, _red),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount(this.label, this.amount, this.color);
  final String label;
  final int amount;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(label, style: Theme.of(context).textTheme.labelMedium),
          Text(formatCOP(amount),
              style: TextStyle(color: color, fontWeight: FontWeight.w600)),
        ],
      );
}

class _ExpenseBarChart extends StatelessWidget {
  const _ExpenseBarChart({required this.items});
  final List<BudgetStatus> items;

  @override
  Widget build(BuildContext context) {
    final maxSpent = items.fold<int>(0, (m, e) => e.spent > m ? e.spent : m);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Gasto por categoría',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            if (maxSpent == 0)
              const SizedBox(
                height: 160,
                child: Center(child: Text('Aún no hay gastos este mes')),
              )
            else
              SizedBox(
                height: 240,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: maxSpent * 1.2,
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 32,
                          getTitlesWidget: (value, meta) => Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              items[value.toInt()].category.icon,
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                        ),
                      ),
                    ),
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipItem: (group, groupIndex, rod, rodIndex) {
                          final s = items[group.x];
                          return BarTooltipItem(
                            '${s.category.name}\n${formatCOP(rod.toY.round())}',
                            const TextStyle(color: Colors.white, fontSize: 12),
                          );
                        },
                      ),
                    ),
                    barGroups: [
                      for (var i = 0; i < items.length; i++)
                        BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: items[i].spent.toDouble(),
                              color: Color(items[i].category.color),
                              width: 16,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}