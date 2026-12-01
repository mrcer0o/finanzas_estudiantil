import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Categorías predefinidas de la app.
enum ExpenseCategory {
  transporte('Transporte', '🚌', Symbols.directions_bus, Color(0xFF42A5F5)),
  comida('Comida', '🍽️', Symbols.restaurant, Color(0xFFFF7043)),
  materiales('Materiales', '📚', Symbols.menu_book, Color(0xFFAB47BC)),
  copias('Copias/Impresiones', '📄', Symbols.print, Color(0xFF7E57C2)),
  arriendoServicios('Arriendo/Servicios', '🏠', Symbols.home, Color(0xFF66BB6A)),
  ocio('Ocio', '🎮', Symbols.sports_esports, Color(0xFFFFCA28)),
  salud('Salud', '💊', Symbols.local_pharmacy, Color(0xFFEC407A)),
  otros('Otros', '🎁', Symbols.category, Color(0xFF9CCC65)),
  ingresos('Ingresos', '💰', Symbols.attach_money, Color(0xFF2E7D32));

  const ExpenseCategory(this.label, this.emoji, this.icon, this.color);

  final String label;
  final String emoji;
  final IconData icon;
  final Color color;

  /// Categorías que se pueden elegir al registrar un gasto.
  static List<ExpenseCategory> get expenseCategories =>
      values.where((c) => c != ingresos).toList();
}