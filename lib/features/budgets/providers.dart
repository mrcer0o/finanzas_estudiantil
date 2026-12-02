import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/database/tables.dart';
import '../transactions/data/transaction_repository.dart';
import '../transactions/providers.dart';
import 'data/budget_repository.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>(
  (ref) => BudgetRepository(ref.watch(appDatabaseProvider)),
);

/// Presupuestos de un mes (YYYYMM).
final budgetsOfMonthProvider = StreamProvider.family<List<BudgetRow>, int>(
  (ref, month) => ref.watch(budgetRepositoryProvider).watchMonth(month),
);

/// Gastos de un mes (el parámetro es el primer día del mes).
final monthExpensesProvider =
    StreamProvider.family<List<TransactionWithCategory>, DateTime>(
  (ref, month) => ref.watch(transactionRepositoryProvider).watchFiltered(
        (month: month, type: TransactionType.expense, categoryId: null),
      ),
);