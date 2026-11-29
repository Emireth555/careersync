import 'package:finalproject/core/theme/app_theme.dart';
import 'package:finalproject/core/theme/stage_style.dart';
import 'package:finalproject/core/utils/formatters.dart';
import 'package:finalproject/core/widgets/account_menu.dart';
import 'package:finalproject/core/widgets/empty_state.dart';
import 'package:finalproject/models/enums.dart';
import 'package:finalproject/providers/data_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MetricsScreen extends ConsumerWidget {
  const MetricsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = ref.watch(metricsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Métricas'),
        actions: const [AccountMenuButton()],
      ),
      body: metrics.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => EmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'No se pudieron cargar tus métricas',
          message: 'Revisa tu conexión e inténtalo de nuevo',
          action: RetryButton(
            onPressed: () => ref.invalidate(applicationsProvider),
          ),
        ),
        data: (m) {
          if (m.total == 0) {
            return const EmptyState(
              icon: Icons.insights_outlined,
              title: 'Aún no hay datos',
              message:
                  'Agrega postulaciones en tu tablero y aquí verás tu avance',
            );
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.work_outline,
                      label: 'Postulaciones',
                      value: '${m.total}',
                      caption: 'en total',
                      color: AppColors.accent,
                      highlight: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.timelapse,
                      label: 'Activas',
                      value: '${m.active}',
                      caption: 'en proceso',
                      color: AppColors.amber,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.mark_email_read_outlined,
                      label: 'Tasa de respuesta',
                      value: '${(m.responseRate * 100).round()}%',
                      caption: '${m.responded} de ${m.total} respondieron',
                      color: AppColors.teal,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.emoji_events_outlined,
                      label: 'Ofertas',
                      value: '${m.count(ApplicationStage.offer)}',
                      caption: 'recibidas',
                      color: AppColors.success,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Distribución por etapa',
                child: Column(
                  children: [
                    for (final stage in ApplicationStage.values)
                      _StageBar(
                        stage: stage,
                        count: m.count(stage),
                        total: m.total,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _SectionCard(
                title: 'Próximas fechas',
                child: m.upcoming.isEmpty
                    ? Text(
                        'No tienes fechas clave próximas. Agrégalas al editar una postulación.',
                        style: Theme.of(context).textTheme.bodySmall,
                      )
                    : Column(
                        children: [
                          for (final app in m.upcoming)
                            _UpcomingTile(
                              title: app.title,
                              company: app.company,
                              date: app.nextDate!,
                            ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.caption,
    required this.color,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final String caption;
  final Color color;

  /// Tarjeta principal: fondo con el degradado de marca y texto blanco.
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final onCard = highlight ? Colors.white : null;
    final captionColor = highlight
        ? Colors.white.withValues(alpha: 0.8)
        : theme.textTheme.bodySmall?.color;

    final content = Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: highlight
                      ? Colors.white.withValues(alpha: 0.18)
                      : color.withValues(alpha: isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 18, color: onCard ?? color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: captionColor,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            value,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: onCard,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            style: theme.textTheme.bodySmall?.copyWith(color: captionColor),
          ),
        ],
      ),
    );

    if (!highlight) return Card(child: content);

    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.brandGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          if (!isDark)
            BoxShadow(
              color: AppColors.accentDeep.withValues(alpha: 0.25),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
        ],
      ),
      child: content,
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _StageBar extends StatelessWidget {
  const _StageBar({
    required this.stage,
    required this.count,
    required this.total,
  });

  final ApplicationStage stage;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = stage.color;
    final fraction = total == 0 ? 0.0 : count / total;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.circle, size: 8, color: color),
              const SizedBox(width: 8),
              Expanded(child: Text(stage.label)),
              Text(
                '$count · ${(fraction * 100).round()}%',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 8,
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
          ),
        ],
      ),
    );
  }
}

class _UpcomingTile extends StatelessWidget {
  const _UpcomingTile({
    required this.title,
    required this.company,
    required this.date,
  });

  final String title;
  final String company;
  final DateTime date;

  String get _relative {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final days = target.difference(today).inDays;
    if (days == 0) return 'Hoy';
    if (days == 1) return 'Mañana';
    return 'En $days días';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              formatShortDate(date).replaceFirst(' ', '\n'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                height: 1.3,
                fontWeight: FontWeight.w600,
                color: AppColors.accent,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
                Text(company, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Text(_relative, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
