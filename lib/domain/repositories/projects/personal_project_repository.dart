import 'package:dayline/domain/entities/task/personal_projects.dart';
import 'package:dayline/domain/repositories/activity/activity_repository.dart';

/// Personal project names saved in the active personal space.
abstract interface class PersonalProjectRepository
    implements ActivityRepository<PersonalProject> {}
