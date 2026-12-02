import 'package:material_ui/material_ui.dart';

import '../features/budgets/presentation/budgets_screen.dart';
import '../features/transactions/presentation/transactions_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [TransactionsScreen(), BudgetsScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.receipt_long), label: 'Transacciones'),
          NavigationDestination(
              icon: Icon(Icons.savings), label: 'Presupuestos'),
        ],
      ),
    );
  }
}