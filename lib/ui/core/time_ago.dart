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

/// "09:05".
String clockTime(DateTime time) {
  final local = time.toLocal();
  String pad(int number) => '$number'.padLeft(2, '0');
  return '${pad(local.hour)}:${pad(local.minute)}';
}

/// Whether both are on the same day where the user is.
bool isSameDay(DateTime a, DateTime b) => _day(a) == _day(b);

/// "Today", "Yesterday", then the date.
String dayLabel(DateTime time, {DateTime? now}) {
  now ??= DateTime.now();
  final day = _day(time);
  final today = _day(now);
  if (day == today) return 'Today';
  if (day == DateTime(today.year, today.month, today.day - 1)) {
    return 'Yesterday';
  }
  final label = '${day.day} ${_months[day.month - 1]}';
  return day.year == today.year ? label : '$label ${day.year}';
}

DateTime _day(DateTime time) {
  final local = time.toLocal();
  return DateTime(local.year, local.month, local.day);
}
