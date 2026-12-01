import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

class AppScaffold extends StatelessWidget {
  const AppScaffold({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (i) => navigationShell.goBranch(
          i,
          initialLocation: i == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(icon: Icon(Symbols.home), label: 'Inicio'),
          NavigationDestination(icon: Icon(Symbols.receipt_long), label: 'Movimientos'),
          NavigationDestination(icon: Icon(Symbols.account_balance_wallet), label: 'Presupuestos'),
          NavigationDestination(icon: Icon(Symbols.bar_chart), label: 'Reportes'),
          NavigationDestination(icon: Icon(Symbols.flag), label: 'Metas'),
        ],
      ),
    );
  }
}