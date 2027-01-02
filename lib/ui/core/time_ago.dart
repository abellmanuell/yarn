const _months = [
  ...['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'],
  ...['Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'],
];

/// "Just now", "5m ago", "2h ago", "3d ago", then the date.
String timeAgo(DateTime time, {DateTime? now}) {
  now ??= DateTime.now();
  final age = now.difference(time);
  if (age.inMinutes < 1) return 'Just now';
  if (age.inHours < 1) return '${age.inMinutes}m ago';
  if (age.inDays < 1) return '${age.inHours}h ago';
  if (age.inDays < 7) return '${age.inDays}d ago';
  final local = time.toLocal();
  final day = '${local.day} ${_months[local.month - 1]}';
  return local.year == now.year ? day : '$day ${local.year}';
}
