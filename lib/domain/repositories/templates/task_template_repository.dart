import 'package:dayline/domain/entities/task/personal_projects.dart';
import 'package:dayline/domain/repositories/activity/activity_repository.dart';

/// Reusable recipes saved in the active personal space.
abstract interface class TaskTemplateRepository
    implements ActivityRepository<StoredTemplate> {}
