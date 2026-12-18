import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/activity/activity.dart';
import 'package:task_management/domain/entities/analytics/task_progress.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/task_checklist.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/domain/entities/task/task_templates.dart';

/// A personal project registry entry.
///
/// Projects are personal: they name a `TaskEntities.metadata.projectId` inside
/// the active personal list or the signed-in member's private productivity
/// space. There is no shared project membership and no member ranking; the
/// registry only groups the viewer's own tasks.
class PersonalProject extends Entry with EquatableMixin {
  /// The project identity stored on each task.
  final String id;

  /// The display name.
  final String name;

  /// Whether the project is archived and hidden from the default list.
  final bool archived;

  const PersonalProject(
    super.date, {
    required this.id,
    required this.name,
    this.archived = false,
  });

  /// Decodes a stored project. [createdAt] comes from the shared journal date.
  factory PersonalProject.fromJson(
    DateTime createdAt,
    Map<String, dynamic> json,
  ) =>
      PersonalProject(
        createdAt,
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        archived: json['archived'] == true,
      );

  /// Encodes the project fields for storage.
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'archived': archived,
      };

  /// Returns a copy with the requested fields replaced.
  PersonalProject copyWith({String? id, String? name, bool? archived}) =>
      PersonalProject(
        date,
        id: id ?? this.id,
        name: name ?? this.name,
        archived: archived ?? this.archived,
      );

  @override
  List<Object?> get props => [date, id, name, archived];
}

/// A persisted task template together with its creation time.
class StoredTemplate extends Entry with EquatableMixin {
  /// The reusable recipe.
  final TaskTemplate template;

  const StoredTemplate(super.date, this.template);

  /// Decodes a stored template from its nested payload.
  factory StoredTemplate.fromJson(
    DateTime createdAt,
    Map<String, dynamic> json,
  ) {
    final raw = json['template'];
    return StoredTemplate(
      createdAt,
      TaskTemplate.fromJson(
        raw is Map ? raw.cast<String, dynamic>() : const <String, dynamic>{},
      ),
    );
  }

  /// Encodes the template for storage.
  Map<String, dynamic> toJson() => {'template': template.toJson()};

  @override
  List<Object?> get props => [date, template];
}

/// Reusable recipes saved in the active personal space.
abstract interface class TaskTemplateRepository
    implements ActivityRepository<StoredTemplate> {}

/// Personal project names saved in the active personal space.
abstract interface class PersonalProjectRepository
    implements ActivityRepository<PersonalProject> {}

/// Normalizes a display name into a stable project identity.
///
/// The result is lowercase, dash-separated and never empty, so a task can point
/// at the project without storing a display-name duplicate. Empty names fall
/// back to `project`.
String projectIdFromName(String name) {
  final normalized = name
      .trim()
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp('^-+|-+\$'), '');
  return normalized.isEmpty ? 'project' : normalized;
}

/// One project with its current progress and visible tasks.
class ProjectSummary extends Equatable {
  /// The project registry entry.
  final PersonalProject project;

  /// Progress over the project's visible tasks.
  final TaskProgress progress;

  /// The project's visible tasks, ordered by planned or deadline moment.
  final List<TaskEntities> tasks;

  const ProjectSummary({
    required this.project,
    required this.progress,
    required this.tasks,
  });

  @override
  List<Object?> get props => [project, progress, tasks];
}

/// Summarizes personal projects over one task snapshot.
///
/// Archived projects are omitted unless [includeArchived] is true. Archived and
/// trashed tasks never enter a project's progress or task list, and cancelled
/// tasks stay in [TaskProgress.cancelled] but out of the completion denominator.
List<ProjectSummary> summarizeProjects(
  Iterable<TaskEntities> tasks, {
  required Iterable<PersonalProject> projects,
  required DateTime now,
  bool includeArchived = false,
}) {
  final visible = tasks.where((task) => !task.isHidden).toList(growable: false);
  final summaries = <ProjectSummary>[];
  for (final project in projects) {
    if (project.archived && !includeArchived) continue;
    final scoped = [
      for (final task in visible)
        if (task.metadata.projectId == project.id) task,
    ]..sort((a, b) {
        final left = a.effectivePlanned ??
            a.effectiveDeadline ??
            a.task.dateTime;
        final right = b.effectivePlanned ??
            b.effectiveDeadline ??
            b.task.dateTime;
        return left.compareTo(right);
      });
    summaries.add(
      ProjectSummary(
        project: project,
        progress: calculateTaskProgress(
          scoped,
          now: now,
          projectId: project.id,
        ),
        tasks: scoped,
      ),
    );
  }
  summaries.sort((a, b) => a.project.name.compareTo(b.project.name));
  return summaries;
}

/// Creates a dateless task from a saved template.
///
/// Template instantiation already drops history, completion, cancellation and
/// archive state and resets checklist items; this helper only adds the default
/// personal project when the template has none.
TaskEntities instantiatePersonalTemplate(
  StoredTemplate stored, {
  String? projectId,
  DateTime? plannedAt,
  DateTime? deadline,
  bool dateless = true,
}) {
  final fresh = instantiateTemplate(
    stored.template,
    plannedAt: plannedAt,
    deadline: deadline,
    dateless: dateless,
  );
  if (fresh.metadata.projectId != null || projectId == null) return fresh;
  return fresh.copyWith(
    metadata: fresh.metadata.copyWith(projectId: projectId),
  );
}

/// Whether a task status should be counted as open personal work.
bool isOpenPersonalTask(TaskEntities task) =>
    !task.isHidden &&
    task.status != TaskStatus.done &&
    task.status != TaskStatus.cancelled;

/// Resets checklist completion on a template's items.
///
/// Templates already drop checklist completion at instantiation. This helper is
/// exposed for presentation previews that want to show the reusable shape
/// without leaking a source task's check state.
List<ChecklistItem> openChecklist(Iterable<ChecklistItem> items) =>
    [for (final item in items) item.copyWith(done: false)];
