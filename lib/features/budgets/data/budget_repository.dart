import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

/// Mes en formato YYYYMM (por ejemplo 202612).
int monthKey(DateTime d) => d.year * 100 + d.month;

class BudgetRepository {
  BudgetRepository(this._db);
  final AppDatabase _db;

  Stream<List<BudgetRow>> watchMonth(int month) =>
      (_db.select(_db.budgets)..where((b) => b.month.equals(month))).watch();

  /// Crea el presupuesto o actualiza el límite si ya existe (categoría + mes).
  Future<void> setLimit({
    required int categoryId,
    required int month,
    required int limit,
  }) async {
    await _db.into(_db.budgets).insert(
          BudgetsCompanion.insert(
            categoryId: categoryId,
            monthlyLimit: limit,
            month: month,
          ),
          onConflict: DoUpdate(
            (old) => BudgetsCompanion(
              monthlyLimit: Value(limit),
              updatedAt: Value(DateTime.now()),
            ),
            target: [_db.budgets.categoryId, _db.budgets.month],
          ),
        );
  }

  Future<void> remove(int id) async {
    await (_db.delete(_db.budgets)..where((b) => b.id.equals(id))).go();
  }
}