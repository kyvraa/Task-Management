import 'package:equatable/equatable.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';

/// The label used when a task has no category.
const String uncategorized = 'Uncategorized';

/// A project a task can belong to.
class TaskProject extends Equatable {
  /// Stable identity.
  final String id;

  /// Display name.
  final String name;

  /// Whether the project has been archived.
  final bool archived;

  const TaskProject({
    required this.id,
    required this.name,
    this.archived = false,
  });

  /// Returns a copy with the requested fields replaced.
  TaskProject copyWith({String? id, String? name, bool? archived}) =>
      TaskProject(
        id: id ?? this.id,
        name: name ?? this.name,
        archived: archived ?? this.archived,
      );

  @override
  List<Object?> get props => [id, name, archived];
}

/// A category a task can belong to.
///
/// Categories are distinct from projects and tags: deleting a category moves
/// its tasks to [uncategorized] instead of deleting the tasks.
class TaskCategory extends Equatable {
  /// Stable identity.
  final String id;

  /// Display name.
  final String name;

  const TaskCategory({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}

/// A tag a task can carry. Tags are additive and independent of category.
class TaskTag extends Equatable {
  /// Stable identity.
  final String id;

  /// Display name.
  final String name;

  const TaskTag({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}

/// What to do with a project's tasks when the project is archived.
enum ProjectArchivePolicy {
  /// Archive every task in the project.
  archiveTasks,

  /// Keep tasks active but detach them from the archived project.
  keepTasks,
}

/// The independent organization axes of a task.
///
/// Project, category, tags and priority are stored separately. Assigning one
/// never rewrites another, which keeps filtering and reporting unambiguous.
class TaskOrganization extends Equatable {
  /// The assigned project, if any.
  final String? projectId;

  /// The assigned category, if any.
  final String? categoryId;

  /// The attached tags.
  final List<String> tagIds;

  /// The task priority.
  final Priority priority;

  const TaskOrganization({
    this.projectId,
    this.categoryId,
    this.tagIds = const <String>[],
    this.priority = Priority.medium,
  });

  /// Reads the organization axes from [task].
  factory TaskOrganization.of(TaskEntities task) => TaskOrganization(
        projectId: task.metadata.projectId,
        categoryId: task.metadata.categoryId,
        tagIds: task.metadata.tagIds,
        priority: task.priority,
      );

  /// Returns the category label, falling back to [uncategorized].
  String get categoryLabel => categoryId ?? uncategorized;

  /// Applies these axes back onto [task].
  TaskEntities applyTo(TaskEntities task) => task.copyWith(
        priority: priority,
        metadata: task.metadata.copyWith(
          projectId: projectId,
          categoryId: categoryId,
          tagIds: tagIds,
        ),
      );

  /// Returns a copy with the requested axes replaced.
  TaskOrganization copyWith({
    String? projectId,
    String? categoryId,
    List<String>? tagIds,
    Priority? priority,
  }) =>
      TaskOrganization(
        projectId: projectId ?? this.projectId,
        categoryId: categoryId ?? this.categoryId,
        tagIds: tagIds ?? this.tagIds,
        priority: priority ?? this.priority,
      );

  @override
  List<Object?> get props => [projectId, categoryId, tagIds, priority];
}

/// Removes a category by moving its tasks to Uncategorized.
List<TaskEntities> deleteCategory(
  Iterable<TaskEntities> tasks,
  String categoryId,
) =>
    [
      for (final task in tasks)
        if (task.metadata.categoryId == categoryId)
          task.copyWith(
            metadata: task.metadata.copyWith(categoryId: null),
          )
        else
          task,
    ];

/// Archives a project and applies [policy] to its tasks.
///
/// [archiveTasks] hides the project's tasks with the project. [keepTasks]
/// detaches the tasks from the project so they remain active under
/// Uncategorized.
List<TaskEntities> archiveProject(
  Iterable<TaskEntities> tasks,
  String projectId, {
  ProjectArchivePolicy policy = ProjectArchivePolicy.keepTasks,
}) =>
    [
      for (final task in tasks)
        if (task.metadata.projectId != projectId)
          task
        else
          switch (policy) {
            ProjectArchivePolicy.archiveTasks => task.copyWith(
                metadata: task.metadata.copyWith(archived: true),
              ),
            ProjectArchivePolicy.keepTasks => task.copyWith(
                metadata: task.metadata.copyWith(projectId: null),
              ),
          },
    ];
