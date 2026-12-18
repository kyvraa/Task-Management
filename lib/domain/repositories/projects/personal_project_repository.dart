import 'package:task_management/domain/entities/task/personal_projects.dart';
import 'package:task_management/domain/repositories/activity/activity_repository.dart';

/// Personal project names saved in the active personal space.
abstract interface class PersonalProjectRepository
    implements ActivityRepository<PersonalProject> {}
