import 'package:task_management/domain/entities/task/personal_projects.dart';
import 'package:task_management/domain/repositories/activity/activity_repository.dart';

/// Reusable recipes saved in the active personal space.
abstract interface class TaskTemplateRepository
    implements ActivityRepository<StoredTemplate> {}
