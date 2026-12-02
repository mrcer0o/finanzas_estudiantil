import 'package:drift/native.dart';
import 'package:finanzas_estudiantil/core/database/app_database.dart';
import 'package:finanzas_estudiantil/core/database/tables.dart';
import 'package:finanzas_estudiantil/features/reports/data/csv_export_service.dart';
import 'package:finanzas_estudiantil/features/reports/data/report_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late ReportRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = ReportRepository(db);
  });
  tearDown(() => db.close());

  Future<void> add(int amount, TransactionType type, int cat, DateTime date) =>
      db.into(db.transactions).insert(TransactionsCompanion.insert(
            amount: amount, type: type, categoryId: cat, date: date));

  test('suma gastos por categoría solo del mes y solo gastos', () async {
    await add(15000, TransactionType.expense, 1, DateTime(2026, 11, 5));
    await add(5000, TransactionType.expense, 1, DateTime(2026, 11, 8));
    await add(30000, TransactionType.expense, 2, DateTime(2026, 11, 9));
    await add(500000, TransactionType.income, 1, DateTime(2026, 11, 10));
    await add(8000, TransactionType.expense, 2, DateTime(2026, 10, 20));

    final r = await repo.watchExpensesByCategory(DateTime(2026, 11)).first;
    expect(r.length, 2);
    expect(r[0].name, 'Comida');
    expect(r[0].total, 30000);
    expect(r[1].name, 'Transporte');
    expect(r[1].total, 20000);
  });

  test('el CSV usa ; y escapa campos con ;', () {
    final csv = buildCsv([
      ExportRow(
        date: DateTime(2026, 11, 5),
        type: 'Gasto',
        category: 'Transporte',
        amount: 15000,
        note: 'bus; ida',
      ),
    ]);
    final lines = csv.split('\r\n');
    expect(lines[0], 'Fecha;Tipo;Categoría;Monto;Nota');
    expect(lines[1], '05/11/2026;Gasto;Transporte;15000;"bus; ida"');
  });
}