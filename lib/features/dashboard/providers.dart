import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../transactions/data/transaction_repository.dart';
import '../transactions/providers.dart';

/// Todos los movimientos de un mes (el parámetro es el primer día del mes).
final monthTransactionsProvider =
    StreamProvider.family<List<TransactionWithCategory>, DateTime>(
  (ref, month) => ref.watch(transactionRepositoryProvider).watchFiltered(
        (month: month, type: null, categoryId: null),
      ),
);