import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/tables.dart';

class CategoryTotal {
  const CategoryTotal({
    required this.name,
    required this.emoji,
    required this.color,
    required this.total,
  });

  final String name;
  final String emoji;
  final int color;
  final int total;
}

class ExportRow {
  const ExportRow({
    required this.date,
    required this.type,
    required this.category,
    required this.amount,
    this.note,
  });

  final DateTime date;
  final String type;
  final String category;
  final int amount;
  final String? note;
}

class ReportRepository {
  ReportRepository(this._db);

  final AppDatabase _db;

  (DateTime, DateTime) _bounds(DateTime month) =>
      (DateTime(month.year, month.month), DateTime(month.year, month.month + 1));

  /// Gasto total por categoría en el mes, de mayor a menor.
  Stream<List<CategoryTotal>> watchExpensesByCategory(DateTime month) {
    final (start, end) = _bounds(month);
    final t = _db.transactions;
    final c = _db.categories;
    final sum = t.amount.sum();

    final query = _db.selectOnly(t).join([
      innerJoin(c, c.id.equalsExp(t.categoryId)),
    ])
      ..addColumns([c.id, c.name, c.icon, c.color, sum])
      ..where(t.type.equalsValue(TransactionType.expense) &
          t.date.isBiggerOrEqualValue(start) &
          t.date.isSmallerThanValue(end))
      ..groupBy([c.id])
      ..orderBy([OrderingTerm.desc(sum)]);

    return query.watch().map((rows) => [
          for (final r in rows)
            CategoryTotal(
              name: r.read(c.name)!,
              emoji: r.read(c.icon)!,
              color: r.read(c.color)!,
              total: r.read(sum) ?? 0,
            ),
        ]);
  }

  /// Todos los movimientos del mes, para exportar.
  Future<List<ExportRow>> monthRows(DateTime month) async {
    final (start, end) = _bounds(month);
    final t = _db.transactions;
    final c = _db.categories;

    final query = _db.select(t).join([
      innerJoin(c, c.id.equalsExp(t.categoryId)),
    ])
      ..where(t.date.isBiggerOrEqualValue(start) &
          t.date.isSmallerThanValue(end))
      ..orderBy([OrderingTerm.asc(t.date)]);

    final rows = await query.get();
    return [
      for (final r in rows)
        ExportRow(
          date: r.readTable(t).date,
          type: r.readTable(t).type == TransactionType.expense
              ? 'Gasto'
              : 'Ingreso',
          category: r.readTable(c).name,
          amount: r.readTable(t).amount,
          note: r.readTable(t).note,
        ),
    ];
  }
}
