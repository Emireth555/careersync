import 'package:finalproject/core/theme/stage_style.dart';
import 'package:finalproject/core/widgets/account_menu.dart';
import 'package:finalproject/core/widgets/empty_state.dart';
import 'package:finalproject/features/community/job_form_screen.dart';
import 'package:finalproject/features/community/widgets/job_card.dart';
import 'package:finalproject/models/enums.dart';
import 'package:finalproject/models/shared_job.dart';
import 'package:finalproject/providers/auth_providers.dart';
import 'package:finalproject/providers/data_providers.dart';
import 'package:finalproject/services/data_exception.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class CommunityScreen extends ConsumerStatefulWidget {
  const CommunityScreen({super.key});

  @override
  ConsumerState<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends ConsumerState<CommunityScreen> {
  WorkMode? _filter;
  bool _onlySaved = false;

  /// Vacantes con una operación en curso; ignora toques repetidos.
  final _pending = <String>{};

  String get _uid => ref.read(authServiceProvider).currentUser!.uid;

  Future<void> _once(String jobId, Future<void> Function() action) async {
    if (!_pending.add(jobId)) return;
    try {
      await action();
    } finally {
      _pending.remove(jobId);
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _run(Future<void> Function() action, {String? success}) async {
    try {
      await action();
      if (success != null) _snack(success);
    } on DataException catch (e) {
      _snack(e.message);
    }
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _openForm() {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const JobFormScreen(),
      ),
    );
  }

  Future<void> _toggleSave(SharedJob job, bool saved) {
    final service = ref.read(jobsServiceProvider);
    return _once(
      job.id,
      () => _run(
        () => saved ? service.unsave(job.id, _uid) : service.save(job.id, _uid),
      ),
    );
  }

  Future<void> _import(SharedJob job) {
    return _once(
      job.id,
      () => _run(
        () => ref.read(jobsServiceProvider).importToBoard(uid: _uid, job: job),
        success: 'Vacante importada a tu tablero',
      ),
    );
  }

  Future<void> _report(SharedJob job) async {
    final ok = await _confirm(
      title: 'Reportar vacante',
      message:
          'Úsalo si es spam, engañosa o un enlace sospechoso. '
          'No se puede deshacer.',
      confirmLabel: 'Reportar',
    );
    if (!ok || !mounted) return;

    await _once(
      job.id,
      () => _run(() async {
        final service = ref.read(jobsServiceProvider);
        final already = await guard(() => service.hasReported(job.id, _uid));
        if (already) throw const DataException('Ya reportaste esta vacante');
        await service.report(job.id, _uid);
      }, success: 'Gracias, tu reporte fue enviado'),
    );
  }

  Future<void> _delete(SharedJob job) async {
    final ok = await _confirm(
      title: 'Eliminar publicación',
      message:
          '¿Eliminar "${job.title}" de ${job.company}? '
          'Dejará de verse para la comunidad.',
      confirmLabel: 'Eliminar',
    );
    if (!ok || !mounted) return;
    await _once(
      job.id,
      () => _run(() => ref.read(jobsServiceProvider).delete(job.id)),
    );
  }

  Future<void> _openLink(String link) async {
    final uri = Uri.tryParse(link);
    if (uri == null || uri.scheme != 'https') {
      _snack('Enlace no válido');
      return;
    }
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened) _snack('No se pudo abrir el enlace');
    } catch (_) {
      _snack('No se pudo abrir el enlace');
    }
  }

  @override
  Widget build(BuildContext context) {
    final jobs = ref.watch(sharedJobsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Comunidad'),
        actions: const [AccountMenuButton()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Publicar'),
      ),
      body: jobs.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => EmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'No se pudo cargar la bolsa de vacantes',
          message: 'Revisa tu conexión e inténtalo de nuevo',
          action: RetryButton(
            onPressed: () => ref.invalidate(sharedJobsProvider),
          ),
        ),
        data: (list) {
          if (list.isEmpty) {
            return EmptyState(
              icon: Icons.groups_outlined,
              title: 'Aún no hay vacantes',
              message:
                  'Sé el primero en compartir una oportunidad '
                  'con la comunidad',
              action: FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: _openForm,
                icon: const Icon(Icons.add),
                label: const Text('Publicar vacante'),
              ),
            );
          }

          final visible = list
              .where((j) => _filter == null || j.mode == _filter)
              // Solo se consultan los marcadores cuando el filtro está activo.
              .where(
                (j) =>
                    !_onlySaved ||
                    ref.watch(jobSavedProvider(j.id)).value == true,
              )
              .toList();
          final myUid = ref.read(authServiceProvider).currentUser?.uid;

          return Column(
            children: [
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        avatar: Icon(
                          _onlySaved ? Icons.bookmark : Icons.bookmark_border,
                          size: 18,
                        ),
                        showCheckmark: false,
                        label: const Text('Guardadas'),
                        selected: _onlySaved,
                        onSelected: (v) => setState(() => _onlySaved = v),
                      ),
                    ),
                    _ModeChip(
                      label: 'Todas',
                      selected: _filter == null,
                      onSelected: () => setState(() => _filter = null),
                    ),
                    for (final m in WorkMode.values)
                      _ModeChip(
                        label: m.label,
                        icon: m.icon,
                        color: m.color,
                        selected: _filter == m,
                        onSelected: () => setState(() => _filter = m),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: visible.isEmpty
                    ? (_onlySaved
                          ? const EmptyState(
                              icon: Icons.bookmark_border,
                              title: 'No tienes vacantes guardadas aquí',
                              message:
                                  'Toca el marcador de una vacante para '
                                  'encontrarla después en este filtro',
                            )
                          : const EmptyState(
                              icon: Icons.search_off,
                              title: 'Sin vacantes con este filtro',
                              message: 'Prueba con otra modalidad',
                            ))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: visible.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, i) {
                          final job = visible[i];
                          final link = job.link;
                          return JobCard(
                            job: job,
                            isAuthor: job.authorId == myUid,
                            onToggleSave: (saved) => _toggleSave(job, saved),
                            onImport: () => _import(job),
                            onAction: (action) => switch (action) {
                              JobAction.report => _report(job),
                              JobAction.delete => _delete(job),
                            },
                            onOpenLink: (link != null && link.isNotEmpty)
                                ? () => _openLink(link)
                                : null,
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

class _ModeChip extends StatelessWidget {
  const _ModeChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
    this.color,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  /// Ícono y color de la modalidad; "Todas" usa el estilo del tema.
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final c = color;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        avatar: icon == null ? null : Icon(icon, size: 16, color: c),
        showCheckmark: c == null,
        label: Text(label),
        selected: selected,
        selectedColor: c?.withValues(alpha: isDark ? 0.28 : 0.16),
        side: (c != null && selected)
            ? BorderSide(color: c.withValues(alpha: 0.55))
            : null,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}
