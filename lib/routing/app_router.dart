import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../shared/widgets/app_scaffold.dart';
import '../shared/widgets/placeholder_page.dart';

GoRoute _route(String path, String title, IconData icon) => GoRoute(
      path: path,
      builder: (context, state) => PlaceholderPage(title: title, icon: icon),
    );

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppScaffold(navigationShell: shell),
      branches: [
        StatefulShellBranch(routes: [_route('/', 'Inicio', Symbols.home)]),
        StatefulShellBranch(routes: [_route('/movimientos', 'Movimientos', Symbols.receipt_long)]),
        StatefulShellBranch(routes: [_route('/presupuestos', 'Presupuestos', Symbols.account_balance_wallet)]),
        StatefulShellBranch(routes: [_route('/reportes', 'Reportes', Symbols.bar_chart)]),
        StatefulShellBranch(routes: [_route('/metas', 'Metas', Symbols.flag)]),
      ],
    ),
  ],
);