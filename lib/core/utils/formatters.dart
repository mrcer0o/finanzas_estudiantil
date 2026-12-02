import 'package:intl/intl.dart';

final _number = NumberFormat.decimalPattern('es_CO');

/// Pesos enteros a texto: 1234567 -> $1.234.567
String formatCOP(int amount) =>
    '${amount < 0 ? '-' : ''}\$${_number.format(amount.abs())}';

const _meses = [
  'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
  'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
];

String monthLabel(DateTime d) => '${_meses[d.month - 1]} ${d.year}';