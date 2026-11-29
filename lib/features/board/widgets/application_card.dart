import 'package:finalproject/core/theme/stage_style.dart';
import 'package:finalproject/core/utils/formatters.dart';
import 'package:finalproject/models/job_application.dart';
import 'package:flutter/material.dart';

enum ApplicationAction { edit, changeStage, delete }

class ApplicationCard extends StatelessWidget {
  const ApplicationCard({
    super.key,
    required this.application,
    required this.onTap,
    required this.onAction,
  });

  final JobApplication application;
  final VoidCallback onTap;
  final ValueChanged<ApplicationAction> onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = application;
    final salary = formatSalary(app.salaryMin, app.salaryMax);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      app.title,
                      style: theme.textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  PopupMenuButton<ApplicationAction>(
                    tooltip: 'Opciones',
                    onSelected: onAction,
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: ApplicationAction.edit,
                        child: Text('Editar'),
                      ),
                      PopupMenuItem(
                        value: ApplicationAction.changeStage,
                        child: Text('Cambiar etapa'),
                      ),
                      PopupMenuItem(
                        value: ApplicationAction.delete,
                        child: Text('Eliminar'),
                      ),
                    ],
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text(app.company, style: theme.textTheme.bodyMedium),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _StageBadge(application: app),
                    _InfoChip(icon: app.mode.icon, label: app.mode.label),
                    if (salary != null)
                      _InfoChip(icon: Icons.payments_outlined, label: salary),
                    _InfoChip(
                      icon: Icons.event_available_outlined,
                      label: 'Aplicaste ${formatShortDate(app.appliedAt)}',
                    ),
                    if (app.nextDate != null)
                      _InfoChip(
                        icon: Icons.event_outlined,
                        label: 'Próximo: ${formatShortDate(app.nextDate!)}',
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StageBadge extends StatelessWidget {
  const _StageBadge({required this.application});

  final JobApplication application;

  @override
  Widget build(BuildContext context) {
    final color = application.stage.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 8, color: color),
          const SizedBox(width: 6),
          Text(
            application.stage.label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outline),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: muted),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 12, color: muted)),
        ],
      ),
    );
  }
}