import 'package:intl/intl.dart';

String formatTimestamp(DateTime? dt) {
  if (dt == null) return '--:--';
  return DateFormat('HH:mm').format(dt.toLocal());
}

String formatDateTime(DateTime? dt) {
  if (dt == null) return '-';
  return DateFormat('yyyy-MM-dd HH:mm').format(dt.toLocal());
}

String formatCountdown(Duration remaining) {
  if (remaining.isNegative || remaining == Duration.zero) {
    return '00:00';
  }
  final days = remaining.inDays;
  final hours = remaining.inHours % 24;
  final minutes = remaining.inMinutes % 60;
  final seconds = remaining.inSeconds % 60;

  if (days > 0) {
    return '${days}h ${hours.toString().padLeft(2, '0')}j ${minutes.toString().padLeft(2, '0')}m';
  }
  if (remaining.inHours > 0) {
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
  return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
}

DateTime? parseDateTimeSafe(dynamic raw) {
  if (raw == null) return null;
  if (raw is DateTime) return raw;
  final s = raw.toString().trim();
  if (s.isEmpty) return null;
  return DateTime.tryParse(s);
}
