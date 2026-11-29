const _months = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun',
  'jul', 'ago', 'sep', 'oct', 'nov', 'dic',
];

String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

String formatShortDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';

String _money(int n) {
  final digits = n.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (m) => ',',
      );
  return '\$$digits';
}

/// Devuelve null si no hay datos de salario.
String? formatSalary(int? min, int? max) {
  if (min == null && max == null) return null;
  if (min != null && max != null) return '${_money(min)} – ${_money(max)}';
  if (min != null) return 'Desde ${_money(min)}';
  return 'Hasta ${_money(max!)}';
}

String formatTimeAgo(DateTime date, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(date);
  if (diff.inMinutes < 1) return 'ahora';
  if (diff.inMinutes < 60) return 'hace ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'hace ${diff.inHours} h';
  if (diff.inDays < 7) return 'hace ${diff.inDays} d';
  return formatShortDate(date);
}