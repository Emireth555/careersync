import 'package:finalproject/core/theme/stage_style.dart';
import 'package:finalproject/core/widgets/account_menu.dart';
import 'package:finalproject/core/widgets/empty_state.dart';
import 'package:finalproject/features/board/application_form_screen.dart';
import 'package:finalproject/features/board/widgets/application_card.dart';
import 'package:finalproject/models/enums.dart';
import 'package:finalproject/models/job_application.dart';
import 'package:finalproject/providers/auth_providers.dart';
import 'package:finalproject/providers/data_providers.dart';
import 'package:finalproject/services/data_exception.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BoardScreen extends ConsumerStatefulWidget {
  const BoardScreen({super.key});

  @override
  ConsumerState<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends ConsumerState<BoardScreen> {
  ApplicationStage? _filter;

  String get _uid => ref.read(authServiceProvider).currentUser!.uid;

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on DataException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  void _openForm([JobApplication? existing]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: existing == null,
        builder: (_) => ApplicationFormScreen(existing: existing),
      ),
    );
  }

  Future<void> _pickStage(JobApplication app) async {
    final selected = await showModalBottomSheet<ApplicationStage>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final s in ApplicationStage.values)
              ListTile(
                leading: Icon(Icons.circle, size: 12, color: s.color),
                title: Text(s.label),
                trailing: s == app.stage ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(ctx, s),
              ),
          ],
        ),
      ),
    );
    if (selected == null || selected == app.stage || !mounted) return;
    await _run(
      () => ref
          .read(applicationsServiceProvider)
          .changeStage(_uid, app.id, selected),
    );
  }

  Future<void> _confirmDelete(JobApplication app) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar postulación'),
        content: Text('¿Eliminar "${app.title}" de ${app.company}? '
            'Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _run(
      () => ref.read(applicationsServiceProvider).delete(_uid, app.id),
    );
  }

  void _onAction(JobApplication app, ApplicationAction action) {
    switch (action) {
      case ApplicationAction.edit:
        _openForm(app);
      case ApplicationAction.changeStage:
        _pickStage(app);
      case ApplicationAction.delete:
        _confirmDelete(app);
    }
  }

  @override
  Widget build(BuildContext context) {
    final applications = ref.watch(applicationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi tablero'),
        actions: const [AccountMenuButton()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Nueva'),
      ),
      body: applications.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => EmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'No se pudieron cargar tus postulaciones',
          message: 'Revisa tu conexión e inténtalo de nuevo',
          action: RetryButton(
            onPressed: () => ref.invalidate(applicationsProvider),
          ),
        ),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.work_outline,
              title: 'Aún no tienes postulaciones',
              message: 'Registra la primera y sigue su avance etapa por etapa',
              action: FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 48),
                ),
                onPressed: () => _openForm(),
                icon: const Icon(Icons.add),
                label: const Text('Agregar postulación'),
              ),
            );
          }

          final visible = _filter == null
              ? list
              : list.where((a) => a.stage == _filter).toList();

          return Column(
            children: [
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: [
                    _FilterChip(
                      label: 'Todas · ${list.length}',
                      selected: _filter == null,
                      onSelected: () => setState(() => _filter = null),
                    ),
                    for (final s in ApplicationStage.values)
                      _FilterChip(
                        label:
                            '${s.label} · ${list.where((a) => a.stage == s).length}',
                        selected: _filter == s,
                        onSelected: () => setState(() => _filter = s),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: visible.isEmpty
                    ? const EmptyState(
                        icon: Icons.inbox_outlined,
                        title: 'Nada en esta etapa',
                        message: 'Cambia el filtro o mueve una postulación aquí',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: visible.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final app = visible[i];
                          return ApplicationCard(
                            application: app,
                            onTap: () => _openForm(app),
                            onAction: (a) => _onAction(app, a),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}