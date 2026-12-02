import '../../../core/database/app_database.dart';
import '../../transactions/data/transaction_repository.dart';

enum BudgetLevel { none, green, yellow, red }

class BudgetStatus {
  const BudgetStatus({
    required this.category,
    required this.budget,
    required this.spent,
  });

  final CategoryRow category;
  final BudgetRow? budget;
  final int spent;

  int? get limit => budget?.monthlyLimit;
  double get progress =>
      (limit == null || limit! <= 0) ? 0 : spent / limit!;
  int get remaining => (limit ?? 0) - spent;

  /// Semáforo: menos de 70 % verde, hasta 90 % amarillo, más de 90 % rojo.
  BudgetLevel get level {
    if (limit == null) return BudgetLevel.none;
    if (progress < 0.7) return BudgetLevel.green;
    if (progress <= 0.9) return BudgetLevel.yellow;
    return BudgetLevel.red;
  }
}

/// Une categorías, presupuestos del mes y gastos del mes.
/// Excluye la categoría de ingresos.
List<BudgetStatus> buildBudgetStatuses({
  required List<CategoryRow> categories,
  required List<BudgetRow> budgets,
  required List<TransactionWithCategory> expenses,
}) {
  final spentBy = <int, int>{};
  for (final e in expenses) {
    spentBy[e.tx.categoryId] = (spentBy[e.tx.categoryId] ?? 0) + e.tx.amount;
  }
  final budgetBy = {for (final b in budgets) b.categoryId: b};
  return [
    for (final c in categories)
      if (c.name != 'Ingresos')
        BudgetStatus(
          category: c,
          budget: budgetBy[c.id],
          spent: spentBy[c.id] ?? 0,
        ),
  ];
}