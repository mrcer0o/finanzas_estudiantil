import '../../../core/database/tables.dart';
import '../../transactions/data/transaction_repository.dart';

class MonthSummary {
  const MonthSummary({required this.income, required this.expense});
  final int income;
  final int expense;
  int get balance => income - expense;
}

/// Suma ingresos y gastos de una lista de movimientos.
MonthSummary summarize(List<TransactionWithCategory> txs) {
  var income = 0;
  var expense = 0;
  for (final e in txs) {
    if (e.tx.type == TransactionType.income) {
      income += e.tx.amount;
    } else {
      expense += e.tx.amount;
    }
  }
  return MonthSummary(income: income, expense: expense);
}