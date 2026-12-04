/// Small, dependency-free relative time helper (`timeago`-style) so the kit
/// does not need `intl` for its core screens.
library;

const List<String> _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String relativeTime(DateTime? date, {DateTime? now}) {
  if (date == null) return '';
  final current = now ?? DateTime.now();
  final diff = current.difference(date);

  if (diff.isNegative) {
    final ahead = date.difference(current);
    if (ahead.inDays >= 1) return 'In ${ahead.inDays}d';
    if (ahead.inHours >= 1) return 'In ${ahead.inHours}h';
    return 'Soon';
  }
  if (diff.inSeconds < 45) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays == 1) return 'Yesterday';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  if (diff.inDays < 30) return '${(diff.inDays / 7).floor()}w ago';
  return formatDate(date);
}

String formatDate(DateTime? date) {
  if (date == null) return '';
  return '${date.day} ${_months[date.month - 1]} ${date.year}';
}

String monthYear(DateTime? date) {
  if (date == null) return 'Undated';
  return '${_months[date.month - 1]} ${date.year}';
}

String formatDateTime(DateTime? date) {
  if (date == null) return '';
  final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final suffix = date.hour >= 12 ? 'pm' : 'am';
  return '${formatDate(date)} · $hour:$minute$suffix';
}
