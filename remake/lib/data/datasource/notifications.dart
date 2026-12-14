import 'package:remake/domain/services/reminder_service.dart';

/// Explicit stub; no platform calls or retained schedules.
class UnavailableReminderService implements ReminderService {
  const UnavailableReminderService();
  @override
  Future<bool> schedule(String taskId, DateTime deadline) async => false;
  @override
  Future<bool> cancel(String taskId) async => false;
}
