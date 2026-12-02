import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/database/tables.dart';
import 'data/transaction_repository.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => TransactionRepository(ref.watch(appDatabaseProvider)),
);

final categoriesProvider = StreamProvider<List<CategoryRow>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.categories)
        ..orderBy([(c) => OrderingTerm.asc(c.sortOrder)]))
      .watch();
});

class TxFilterNotifier extends Notifier<TxFilter> {
  @override
  TxFilter build() {
    final now = DateTime.now();
    return (month: DateTime(now.year, now.month), type: null, categoryId: null);
  }

  void setType(TransactionType? type) =>
      state = (month: state.month, type: type, categoryId: state.categoryId);

  void setCategory(int? id) =>
      state = (month: state.month, type: state.type, categoryId: id);

  void shiftMonth(int delta) => state = (
        month: DateTime(state.month.year, state.month.month + delta),
        type: state.type,
        categoryId: state.categoryId,
      );
}

final txFilterProvider =
    NotifierProvider<TxFilterNotifier, TxFilter>(TxFilterNotifier.new);

final filteredTransactionsProvider =
    StreamProvider<List<TransactionWithCategory>>((ref) {
  return ref
      .watch(transactionRepositoryProvider)
      .watchFiltered(ref.watch(txFilterProvider));
});