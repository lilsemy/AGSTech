String formatDateTime(DateTime? dt, {bool includeYear = true}) {
  if (dt == null) return '-';
  final local = dt.toLocal();
  final d = local.day.toString().padLeft(2, '0');
  final m = local.month.toString().padLeft(2, '0');
  final h = local.hour.toString().padLeft(2, '0');
  final min = local.minute.toString().padLeft(2, '0');
  return includeYear ? '$d.$m.${local.year} $h:$min' : '$d.$m. $h:$min';
}
