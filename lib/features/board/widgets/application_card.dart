import 'package:finalproject/core/theme/app_theme.dart';
import 'package:finalproject/core/theme/stage_style.dart';
import 'package:finalproject/core/utils/formatters.dart';
import 'package:finalproject/core/widgets/company_avatar.dart';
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
        // Franja lateral con el color de la etapa.
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: app.stage.color, width: 4)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CompanyAvatar(name: app.company),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            app.title,
                            style: theme.textTheme.titleMedium,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            app.company,
                            style: theme.textTheme.bodySmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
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
                          color: AppColors.accent,
                        ),
                    ],
                  ),
                ),
              ],
            ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // En oscuro se aclara el texto para mantener el contraste.
    final textColor = isDark ? Color.lerp(color, Colors.white, 0.35)! : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.12),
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
              color: textColor,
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
  const _InfoChip({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;

  /// Si se indica, el chip se resalta con ese color (p. ej. próxima fecha).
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
          Text(label, style: TextStyle(fontSize: 12, color: muted)),
        ],
      ),
    );
  }
}
