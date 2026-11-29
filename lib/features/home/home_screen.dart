import 'package:finalproject/core/widgets/account_menu.dart';
import 'package:finalproject/core/widgets/empty_state.dart';
import 'package:finalproject/features/board/board_screen.dart';
import 'package:flutter/material.dart';
import 'package:finalproject/features/metrics/metrics_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          BoardScreen(),
                    MetricsScreen(),
          _ComingSoon(title: 'Comunidad'),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.view_kanban_outlined),
            selectedIcon: Icon(Icons.view_kanban),
            label: 'Tablero',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Métricas',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Comunidad',
          ),
        ],
      ),
    );
  }
}

/// Temporal: se reemplaza en las Fases 5 y 6.
class _ComingSoon extends StatelessWidget {
  const _ComingSoon({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: const [AccountMenuButton()]),
      body: const EmptyState(
        icon: Icons.construction_outlined,
        title: 'Próximamente',
      ),
    );
  }
}