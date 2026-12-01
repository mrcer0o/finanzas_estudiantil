import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../constants/categories.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Categories, Transactions, Budgets, Goals, FixedExpenses, AppSettings],
)
class AppDatabase extends _$AppDatabase {
  /// Sin parámetros usa la base real del dispositivo.
  /// Las pruebas pasan una base en memoria.
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'finanzas_estudiantil'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedCategories();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _seedCategories() async {
    await batch((b) {
      b.insertAll(categories, [
        for (final (i, c) in ExpenseCategory.values.indexed)
          CategoriesCompanion.insert(
            name: c.label,
            icon: c.emoji,
            color: c.color.toARGB32(),
            sortOrder: Value(i),
          ),
      ]);
    });
  }
}