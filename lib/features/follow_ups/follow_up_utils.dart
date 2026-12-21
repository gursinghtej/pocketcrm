import 'package:material_ui/material_ui.dart';

bool isFollowUpDue(DateTime? followUpDate, {DateTime? now}) {
  if (followUpDate == null) return false;

  final today = DateUtils.dateOnly(now ?? DateTime.now());
  return !DateUtils.dateOnly(followUpDate).isAfter(today);
}
