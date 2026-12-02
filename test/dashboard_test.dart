import 'package:drift/native.dart';
import 'package:finanzas_estudiantil/core/database/app_database.dart';
import 'package:finanzas_estudiantil/core/database/tables.dart';
import 'package:finanzas_estudiantil/features/budgets/domain/budget_status.dart';
import 'package:finanzas_estudiantil/features/dashboard/domain/month_summary.dart';
import 'package:finanzas_estudiantil/features/transactions/data/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late TransactionRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = TransactionRepository(db);
  });
  tearDown(() => db.close());

  test('resumen del mes y gasto por categoría', () async {
    final cats = await db.select(db.categories).get();
    final ingresos = cats.firstWhere((c) => c.name == 'Ingresos');
    final transporte = cats.firstWhere((c) => c.name == 'Transporte');

    await repo.add(
        amount: 500000,
        type: TransactionType.income,
        categoryId: ingresos.id,
        date: DateTime(2026, 12, 1));
    await repo.add(
        amount: 20000,
        type: TransactionType.expense,
        categoryId: transporte.id,
        date: DateTime(2026, 12, 2));
    await repo.add(
        amount: 10000,
        type: TransactionType.expense,
        categoryId: transporte.id,
        date: DateTime(2026, 12, 3));

    final txs = await repo
        .watchFiltered((month: DateTime(2026, 12), type: null, categoryId: null))
        .first;

    final s = summarize(txs);
    expect(s.income, 500000);
    expect(s.expense, 30000);
    expect(s.balance, 470000);

    final byCategory = buildBudgetStatuses(
      categories: cats,
      budgets: const [],
      expenses:
          txs.where((e) => e.tx.type == TransactionType.expense).toList(),
    );
    expect(byCategory.length, 8); // sin la categoría Ingresos
    expect(
      byCategory.firstWhere((b) => b.category.name == 'Transporte').spent,
      30000,
    );
  });
}