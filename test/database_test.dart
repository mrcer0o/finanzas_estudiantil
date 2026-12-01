import 'package:drift/native.dart';
import 'package:finanzas_estudiantil/core/database/app_database.dart';
import 'package:finanzas_estudiantil/core/database/tables.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('crea las 9 categorías iniciales', () async {
    final all = await db.select(db.categories).get();
    expect(all.length, 9);
  });

  test('inserta y lee una transacción', () async {
    await db.into(db.transactions).insert(
          TransactionsCompanion.insert(
            amount: 15000,
            type: TransactionType.expense,
            categoryId: 1,
            date: DateTime(2026, 11, 30),
          ),
        );
    final rows = await db.select(db.transactions).get();
    expect(rows.single.amount, 15000);
  });
}