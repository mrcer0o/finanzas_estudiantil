import 'package:drift/native.dart';
import 'package:finanzas_estudiantil/core/database/app_database.dart';
import 'package:finanzas_estudiantil/core/database/tables.dart';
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

  TxFilter filter({TransactionType? type, int? categoryId}) =>
      (month: DateTime(2026, 11), type: type, categoryId: categoryId);

  test('filtra por mes, tipo y categoría', () async {
    await repo.add(
        amount: 15000,
        type: TransactionType.expense,
        categoryId: 1,
        date: DateTime(2026, 11, 5));
    await repo.add(
        amount: 500000,
        type: TransactionType.income,
        categoryId: 1,
        date: DateTime(2026, 11, 10));
    await repo.add(
        amount: 8000,
        type: TransactionType.expense,
        categoryId: 2,
        date: DateTime(2026, 10, 20));

    final all = await repo.watchFiltered(filter()).first;
    expect(all.length, 2); // la de octubre queda fuera
    expect(all.first.tx.amount, 500000); // la más reciente primero

    final expenses =
        await repo.watchFiltered(filter(type: TransactionType.expense)).first;
    expect(expenses.single.tx.amount, 15000);
    expect(expenses.single.category.id, 1);

    final cat2 = await repo.watchFiltered(filter(categoryId: 2)).first;
    expect(cat2, isEmpty); // la categoría 2 solo tiene movimiento en octubre
  });

  test('edita y elimina una transacción', () async {
    final id = await repo.add(
        amount: 15000,
        type: TransactionType.expense,
        categoryId: 1,
        date: DateTime(2026, 11, 5));

    await repo.edit(id,
        amount: 20000,
        type: TransactionType.expense,
        categoryId: 1,
        date: DateTime(2026, 11, 5));
    var rows = await repo.watchFiltered(filter()).first;
    expect(rows.single.tx.amount, 20000);

    await repo.remove(id);
    rows = await repo.watchFiltered(filter()).first;
    expect(rows, isEmpty);
  });
}