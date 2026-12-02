import 'package:drift/native.dart';
import 'package:finanzas_estudiantil/core/database/app_database.dart';
import 'package:finanzas_estudiantil/features/budgets/data/budget_repository.dart';
import 'package:finanzas_estudiantil/features/budgets/domain/budget_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late BudgetRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = BudgetRepository(db);
  });
  tearDown(() => db.close());

  test('setLimit crea y luego actualiza sin duplicar (categoría + mes)',
      () async {
    await repo.setLimit(categoryId: 1, month: 202612, limit: 200000);
    await repo.setLimit(categoryId: 1, month: 202612, limit: 250000);
    await repo.setLimit(categoryId: 1, month: 202701, limit: 100000);

    final dic = await repo.watchMonth(202612).first;
    expect(dic.length, 1);
    expect(dic.single.monthlyLimit, 250000);

    final ene = await repo.watchMonth(202701).first;
    expect(ene.single.monthlyLimit, 100000);
  });

  test('semáforo: verde < 70 %, amarillo hasta 90 %, rojo más de 90 %',
      () async {
    await repo.setLimit(categoryId: 1, month: 202612, limit: 200000);
    final budget = (await repo.watchMonth(202612).first).single;
    final category = (await db.select(db.categories).get()).first;

    BudgetStatus at(int spent) =>
        BudgetStatus(category: category, budget: budget, spent: spent);

    expect(at(100000).level, BudgetLevel.green); // 50 %
    expect(at(160000).level, BudgetLevel.yellow); // 80 %
    expect(at(210000).level, BudgetLevel.red); // 105 %
    expect(
      BudgetStatus(category: category, budget: null, spent: 5000).level,
      BudgetLevel.none,
    );
  });
}