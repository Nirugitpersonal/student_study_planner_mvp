import 'package:intl/intl.dart';

String formatDate(DateTime date) => DateFormat('EEE, MMM d').format(date);

int daysUntil(DateTime date) {
  final today = DateTime.now();
  final nowDate = DateTime(today.year, today.month, today.day);
  final target = DateTime(date.year, date.month, date.day);
  return target.difference(nowDate).inDays;
}
