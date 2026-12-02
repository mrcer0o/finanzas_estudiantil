import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/tables.dart';

/// Filtro de la lista: mes, tipo y categoría opcionales.
typedef TxFilter = ({DateTime month, TransactionType? type, int? categoryId});

class TransactionWithCategory {
  const TransactionWithCategory(this.tx, this.category);
  final TransactionRow tx;
  final CategoryRow category;
}

class TransactionRepository {
  TransactionRepository(this._db);
  final AppDatabase _db;

  Stream<List<TransactionWithCategory>> watchFiltered(TxFilter f) {
    final t = _db.transactions;
    final c = _db.categories;
    final start = DateTime(f.month.year, f.month.month, 1);
    final end = DateTime(f.month.year, f.month.month + 1, 1);

    final query = _db.select(t).join([
      innerJoin(c, c.id.equalsExp(t.categoryId)),
    ])
      ..where(t.date.isBiggerOrEqualValue(start) & t.date.isSmallerThanValue(end))
      ..orderBy([OrderingTerm.desc(t.date), OrderingTerm.desc(t.id)]);

    if (f.type != null) query.where(t.type.equalsValue(f.type!));
    if (f.categoryId != null) query.where(t.categoryId.equals(f.categoryId!));

    return query.watch().map((rows) => [
          for (final r in rows)
            TransactionWithCategory(r.readTable(t), r.readTable(c)),
        ]);
  }

  Future<int> add({
    required int amount,
    required TransactionType type,
    required int categoryId,
    required DateTime date,
    String? note,
  }) =>
      _db.into(_db.transactions).insert(
            TransactionsCompanion.insert(
              amount: amount,
              type: type,
              categoryId: categoryId,
              date: date,
              note: Value(note),
            ),
          );

  Future<void> edit(
    int id, {
    required int amount,
    required TransactionType type,
    required int categoryId,
    required DateTime date,
    String? note,
  }) async {
    await (_db.update(_db.transactions)..where((t) => t.id.equals(id))).write(
      TransactionsCompanion(
        amount: Value(amount),
        type: Value(type),
        categoryId: Value(categoryId),
        date: Value(date),
        note: Value(note),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> remove(int id) async {
    await (_db.delete(_db.transactions)..where((t) => t.id.equals(id))).go();
  }
}