import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import 'data/csv_export_service.dart';
import 'data/report_repository.dart';

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => ReportRepository(ref.watch(appDatabaseProvider)),
);

final csvExportServiceProvider = Provider<CsvExportService>(
  (ref) => CsvExportService(ref.watch(reportRepositoryProvider)),
);

final expensesByCategoryProvider =
    StreamProvider.family<List<CategoryTotal>, DateTime>(
  (ref, month) =>
      ref.watch(reportRepositoryProvider).watchExpensesByCategory(month),
);