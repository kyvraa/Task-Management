import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/domain/entities/analytics/task_progress.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/services/reminder_service.dart';
import 'package:task_management/domain/entities/task/task_actions.dart';
import 'package:task_management/domain/entities/task/task_checklist.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_metadata.dart';
import 'package:task_management/domain/entities/task/task_organization.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';
import 'package:task_management/domain/entities/task/task_templates.dart';
import 'package:task_management/domain/entities/task/task_views.dart';

TaskEntities buildTask(
  String id, {
  DateTime? planned,
  DateTime? deadline,
  bool deadlineDateOnly = false,
  List<ChecklistItem> checklist = const <ChecklistItem>[],
  String? projectId,
  String? categoryId,
  List<String> tagIds = const <String>[],
}) =>
    TaskEntities(
      id: id,
      priority: Priority.medium,
      task: TaskData(title: id, dateTime: planned ?? deadline ?? DateTime(2026)),
      metadata: TaskMetadata(
        plannedAt: planned,
        deadline: deadline,
        deadlineDateOnly: deadlineDateOnly,
        dateless: planned == null && deadline == null,
        checklist: checklist,
        projectId: projectId,
        categoryId: categoryId,
        tagIds: tagIds,
      ),
    );

void main() {
  group('quick create and scheduling', () {
    test('title-only create is dateless and lands in Inbox', () {
      final task = quickCreateTask('  Buy milk ', at: DateTime(2026, 1, 1));
      expect(task.task.title, 'Buy milk');
      expect(task.metadata.dateless, isTrue);
      expect(task.effectivePlanned, isNull);
      expect(task.effectiveDeadline, isNull);
      expect(task.status, TaskStatus.toDo);
      expect(inboxTasks([task]), [task]);
      expect(todayTasks([task], DateTime(2026, 1, 1)), isEmpty);
    });

    test('planned date and deadline are independent', () {
      final task = buildTask(
        'a',
        planned: DateTime(2026, 1, 1),
        deadline: DateTime(2026, 1, 5),
      );
      expect(task.effectivePlanned, DateTime(2026, 1, 1));
      expect(task.effectiveDeadline, DateTime(2026, 1, 5));
      expect(task.isOverdueAt(DateTime(2026, 1, 3)), isFalse);
      expect(task.isOverdueAt(DateTime(2026, 1, 6)), isTrue);
    });

    test('date-only deadline is overdue only after the local day ends', () {
      final task = buildTask(
        'a',
        deadline: DateTime(2026, 1, 1),
        deadlineDateOnly: true,
      );
      expect(task.isOverdueAt(DateTime(2026, 1, 1, 23, 59)), isFalse);
      expect(task.isOverdueAt(DateTime(2026, 1, 2)), isTrue);
    });

    test('legacy tasks fall back to the stored dateTime deadline', () {
      final legacy = TaskEntities(
        priority: Priority.low,
        task: TaskData(title: 'legacy', dateTime: DateTime(2026, 1, 1)),
      );
      expect(legacy.effectiveDeadline, DateTime(2026, 1, 1));
      expect(legacy.isOverdueAt(DateTime(2026, 1, 1)), isFalse);
      expect(legacy.isOverdueAt(DateTime(2026, 1, 2)), isTrue);
    });
  });

  group('lifecycle transitions', () {
    test('completion records time and actor and keeps history on reopen', () {
      final task = buildTask('a', planned: DateTime(2026, 1, 1));
      final inProgress = changeStatus(
        task,
        TaskStatus.inProgress,
        at: DateTime(2026, 1, 1, 9),
        actor: 'alice',
      ).task!;
      expect(inProgress.status, TaskStatus.inProgress);
      final blocked = changeStatus(
        inProgress,
        TaskStatus.blocked,
        at: DateTime(2026, 1, 1, 10),
      ).task!;
      expect(blocked.status, TaskStatus.blocked);
      final done = changeStatus(
        blocked,
        TaskStatus.done,
        at: DateTime(2026, 1, 1, 11),
        actor: 'alice',
      ).task!;
      expect(done.status, TaskStatus.done);
      expect(done.metadata.completedAt, DateTime(2026, 1, 1, 11));
      expect(done.metadata.completedBy, 'alice');
      final reopened = changeStatus(
        done,
        TaskStatus.toDo,
        at: DateTime(2026, 1, 2),
      ).task!;
      expect(reopened.status, TaskStatus.toDo);
      expect(reopened.metadata.history.length, 4);
      expect(
        reopened.metadata.history.where((entry) => entry.status == TaskStatus.done),
        isNotEmpty,
      );
      expect(reopened.metadata.completedAt, DateTime(2026, 1, 1, 11));
    });

    test('required checklist items gate completion but optional ones do not', () {
      const openRequired = ChecklistItem(
        id: 'r',
        title: 'Sign contract',
        required: true,
      );
      const optional = ChecklistItem(id: 'o', title: 'Attach notes');
      final task = buildTask('a', checklist: [openRequired, optional]);
      final rejected = changeStatus(task, TaskStatus.done);
      expect(rejected.isSuccess, isFalse);
      expect(rejected.error, contains('Sign contract'));
      final ready = task.copyWith(
        metadata: task.metadata.copyWith(
          checklist: toggleChecklistItem(task.metadata.checklist, 'r'),
        ),
      );
      expect(checklistSatisfied(ready.metadata.checklist), isTrue);
      expect(changeStatus(ready, TaskStatus.done).isSuccess, isTrue);
    });

    test('cancellation records a reason and stops reminders', () {
      final now = DateTime(2026, 1, 1, 8);
      final task = buildTask('a', deadline: DateTime(2026, 1, 2));
      final cancelled = changeStatus(
        task,
        TaskStatus.cancelled,
        at: now,
        reason: 'Not needed',
      ).task!;
      expect(cancelled.metadata.cancelReason, 'Not needed');
      expect(cancelled.status, TaskStatus.cancelled);
      expect(reminderPlan([cancelled], now), isEmpty);
      expect(reminderPlan([task], now), {'a': DateTime(2026, 1, 2).toUtc()});
    });

    test('archive, trash and restore are reversible', () {
      final task = buildTask('a');
      final archived = archiveTask(task);
      expect(archived.metadata.archived, isTrue);
      expect(archived.isHidden, isTrue);
      expect(unarchiveTask(archived).metadata.archived, isFalse);
      final trashed = trashTask(task);
      expect(trashed.metadata.trashed, isTrue);
      final restored = restoreTask(trashed);
      expect(restored.metadata.trashed, isFalse);
      expect(restored.metadata.archived, isFalse);
    });

    test('bulk changes isolate one failing task from the rest', () {
      final results = bulkApply([buildTask('a'), buildTask('b')], (task) {
        if (task.id == 'b') throw StateError('invalid');
        return task;
      });
      expect(results.first.isSuccess, isTrue);
      expect(results.last.isSuccess, isFalse);
      expect(results.last.error, contains('invalid'));
    });

    test('bulk completion reports one result per task', () {
      final ready = buildTask('ready');
      final blocked = buildTask(
        'blocked',
        checklist: [
          const ChecklistItem(id: 'r', title: 'Required', required: true),
        ],
      );
      final results = bulkChangeStatus([ready, blocked], TaskStatus.done);
      expect(results.length, 2);
      expect(results.firstWhere((r) => r.id == 'ready').isSuccess, isTrue);
      expect(results.firstWhere((r) => r.id == 'blocked').isSuccess, isFalse);
      expect(results.firstWhere((r) => r.id == 'blocked').error, isNotNull);
    });
  });

  group('views dedupe and shared identity', () {
    test('a task matching planned and deadline days appears once in Today', () {
      final day = DateTime(2026, 1, 1);
      final task = buildTask('a', planned: day, deadline: day);
      expect(todayTasks([task], day), [task]);
    });

    test('the same task identity is preserved across views', () {
      final now = DateTime(2026, 1, 1);
      final task = buildTask('a', planned: now);
      expect(todayTasks([task], now).single.id, 'a');
      expect(calendarTaskGroups([task]).values.single.single.id, 'a');
      expect(tasksByProject([task])['Uncategorized']!.single.id, 'a');
    });

    test('inbox, today and upcoming partition by scheduling', () {
      final now = DateTime(2026, 1, 1);
      final dateless = buildTask('inbox');
      final today = buildTask('today', planned: now);
      final future = buildTask('future', planned: DateTime(2026, 1, 5));
      final tasks = [dateless, today, future];
      expect(inboxTasks(tasks).map((t) => t.id), ['inbox']);
      expect(todayTasks(tasks, now).map((t) => t.id), ['today']);
      expect(upcomingTasks(tasks, now).map((t) => t.id), ['future']);
    });

    test('cancelled and hidden tasks leave active views', () {
      final now = DateTime(2026, 1, 1);
      final cancelled = changeStatus(
        buildTask('cancelled', planned: now),
        TaskStatus.cancelled,
        at: now,
      ).task!;
      final archived = archiveTask(buildTask('archived', planned: now));
      expect(todayTasks([cancelled, archived], now), isEmpty);
      expect(calendarTaskGroups([cancelled, archived]), isEmpty);
    });
  });

  group('organization', () {
    test('project, category, tags and priority stay distinct', () {
      final task = buildTask(
        'a',
        projectId: 'p',
        categoryId: 'c',
        tagIds: ['t'],
      );
      final organization = TaskOrganization.of(task);
      expect(organization.projectId, 'p');
      expect(organization.categoryId, 'c');
      expect(organization.tagIds, ['t']);
      expect(organization.priority, Priority.medium);
      final updated = organization
          .copyWith(priority: Priority.high, tagIds: ['t', 'u'])
          .applyTo(task);
      expect(updated.metadata.projectId, 'p');
      expect(updated.metadata.categoryId, 'c');
      expect(updated.metadata.tagIds, ['t', 'u']);
      expect(updated.priority, Priority.high);
    });

    test('deleting a category moves its tasks to Uncategorized', () {
      final task = buildTask('a', categoryId: 'c');
      final other = buildTask('b', categoryId: 'd');
      final result = deleteCategory([task, other], 'c');
      expect(result.first.metadata.categoryId, isNull);
      expect(TaskOrganization.of(result.first).categoryLabel, uncategorized);
      expect(result.last.metadata.categoryId, 'd');
    });

    test('archiving a project either archives or detaches its tasks', () {
      final tasks = [
        buildTask('a', projectId: 'p'),
        buildTask('b', projectId: 'q'),
      ];
      final kept = archiveProject(tasks, 'p');
      expect(kept.first.metadata.projectId, isNull);
      expect(kept.first.metadata.archived, isFalse);
      final archived = archiveProject(
        tasks,
        'p',
        policy: ProjectArchivePolicy.archiveTasks,
      );
      expect(archived.first.metadata.archived, isTrue);
      expect(archived.last.metadata.archived, isFalse);
    });
  });

  group('templates', () {
    test('instantiation copies fields without history or completion', () {
      final source = buildTask(
        'source',
        planned: DateTime(2026, 1, 1),
        checklist: [const ChecklistItem(id: 'r', title: 'Step', required: true)],
        projectId: 'p',
        categoryId: 'c',
        tagIds: ['t'],
      );
      final done = changeStatus(
        source,
        TaskStatus.done,
        at: DateTime(2026, 1, 2),
        actor: 'alice',
        allowIncompleteChecklist: true,
      ).task!;
      final template = TaskTemplate.fromTask('tpl', done);
      final fresh = instantiateTemplate(template, dateless: true);
      expect(fresh.metadata.history, isEmpty);
      expect(fresh.complete, isFalse);
      expect(fresh.metadata.completedAt, isNull);
      expect(fresh.metadata.cancelled, isFalse);
      expect(fresh.metadata.templateId, 'tpl');
      expect(fresh.metadata.checklist.single.done, isFalse);
      expect(fresh.metadata.projectId, 'p');
      expect(fresh.metadata.categoryId, 'c');
      expect(fresh.metadata.tagIds, ['t']);
    });
  });

  group('progress', () {
    test('cancelled tasks are separate and hidden tasks leave the scope', () {
      final now = DateTime(2026, 1, 1);
      final done = changeStatus(
        buildTask('done'),
        TaskStatus.done,
        at: now,
      ).task!;
      final open = buildTask('open');
      final cancelled = changeStatus(
        buildTask('cancelled'),
        TaskStatus.cancelled,
        at: now,
      ).task!;
      final archived = archiveTask(buildTask('archived'));
      final progress = calculateTaskProgress(
        [done, open, cancelled, archived],
        now: now,
      );
      expect(progress.total, 3);
      expect(progress.done, 1);
      expect(progress.open, 1);
      expect(progress.cancelled, 1);
      expect(progress.denominator, 2);
      expect(progress.ratio, 0.5);
    });

    test('project scope only counts the requested project', () {
      final now = DateTime(2026, 1, 1);
      final project = buildTask('a', projectId: 'p');
      final other = buildTask('b', projectId: 'q');
      final progress = calculateTaskProgress(
        [project, other],
        now: now,
        projectId: 'p',
      );
      expect(progress.total, 1);
    });
  });
}
