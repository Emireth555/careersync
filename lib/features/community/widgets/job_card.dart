import 'package:finalproject/core/theme/app_theme.dart';
import 'package:finalproject/core/theme/stage_style.dart';
import 'package:finalproject/core/utils/formatters.dart';
import 'package:finalproject/core/widgets/company_avatar.dart';
import 'package:finalproject/models/shared_job.dart';
import 'package:finalproject/providers/data_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum JobAction { report, delete }

class JobCard extends ConsumerWidget {
  const JobCard({
    super.key,
    required this.job,
    required this.isAuthor,
    required this.onToggleSave,
    required this.onImport,
    required this.onAction,
    this.onOpenLink,
  });

  final SharedJob job;
  final bool isAuthor;
  final void Function(bool currentlySaved) onToggleSave;
  final VoidCallback onImport;
  final ValueChanged<JobAction> onAction;
  final VoidCallback? onOpenLink;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final savedState = ref.watch(jobSavedProvider(job.id));
    final saved = savedState.value ?? false;
    final muted = theme.textTheme.bodySmall?.color;
    final isDark = theme.brightness == Brightness.dark;
    // Cada vacante tiene su propio color (por id), igual que su avatar.
    final brand = CompanyAvatar.colorFor(job.id);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          // Mismo RGB con alfa 0 al final: desvanecer hacia "transparent"
          // (negro) oscurecería el centro.
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0, 0.65],
            colors: [
              brand.withValues(alpha: isDark ? 0.14 : 0.08),
              brand.withValues(alpha: 0),
            ],
          ),
          border: Border(top: BorderSide(color: brand, width: 3)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CompanyAvatar(name: job.company, colorKey: job.id),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          job.title,
                          style: theme.textTheme.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          job.company,
                          style: theme.textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<JobAction>(
                    tooltip: 'Opciones',
                    onSelected: onAction,
                    itemBuilder: (_) => [
                      if (isAuthor)
                        const PopupMenuItem(
                          value: JobAction.delete,
                          child: Text('Eliminar mi publicación'),
                        )
                      else
                        const PopupMenuItem(
                          value: JobAction.report,
                          child: Text('Reportar'),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Chip(
                      icon: job.mode.icon,
                      label: job.mode.label,
                      color: job.mode.color,
                    ),
                    if (job.location.isNotEmpty)
                      _Chip(icon: Icons.place_outlined, label: job.location),
                    _Chip(
                      icon: Icons.schedule,
                      label: formatTimeAgo(job.createdAt),
                    ),
                    if (isAuthor)
                      _Chip(
                        icon: Icons.person_outline,
                        label: 'Tu publicación',
                        color: AppColors.teal,
                      ),
                  ],
                ),
              ),
              if (job.description.isNotEmpty) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    job.description,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
              const SizedBox(height: 4),
              Row(
                children: [
                  TextButton.icon(
                    // Hasta saber si ya está guardada, no se permite tocar.
                    onPressed: savedState.hasValue
                        ? () => onToggleSave(saved)
                        : null,
                    icon: Icon(
                      saved ? Icons.bookmark : Icons.bookmark_border,
                      size: 20,
                    ),
                    label: Text('${job.saveCount}'),
                    style: TextButton.styleFrom(
                      foregroundColor: saved
                          ? theme.colorScheme.primary
                          : muted,
                    ),
                  ),
                  const Spacer(),
                  if (onOpenLink != null)
                    IconButton(
                      tooltip: 'Ver oferta',
                      icon: const Icon(Icons.open_in_new, size: 20),
                      onPressed: onOpenLink,
                    ),
                  const SizedBox(width: 4),
                  // Acción principal: botón tonal índigo, compacto.
                  FilledButton.tonalIcon(
                    onPressed: onImport,
                    icon: const Icon(Icons.add_task, size: 18),
                    label: const Text('Importar'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 40),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      elevation: 0,
                      backgroundColor: AppColors.accent.withValues(
                        alpha: isDark ? 0.24 : 0.12,
                      ),
                      foregroundColor: isDark
                          ? AppColors.accentSoft
                          : AppColors.accentDeep,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;

  /// Si se indica, el chip se resalta con ese color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = color ?? theme.textTheme.bodySmall?.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color?.withValues(alpha: 0.10),
        border: Border.all(
          color: color?.withValues(alpha: 0.35) ?? theme.colorScheme.outline,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: muted),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: muted),
            ),
          ),
        ],
      ),
    );
  }
}
