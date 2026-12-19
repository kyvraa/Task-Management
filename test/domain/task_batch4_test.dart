import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/domain/entities/analytics/task_analytics.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/entities/task/focus.dart';
import 'package:task_management/domain/entities/task/personal_projects.dart';
import 'package:task_management/domain/entities/task/task_checklist.dart';
import 'package:task_management/domain/entities/task/task_lifecycle.dart';
import 'package:task_management/domain/entities/task/task_metadata.dart';
import 'package:task_management/domain/entities/task/task_templates.dart';
import 'package:task_management/domain/entities/task/task_schedule.dart';

TaskEntities buildTask(
  String id, {
  DateTime? planned,
  DateTime? deadline,
  bool complete = false,
  DateTime? completedAt,
  String? completedBy,
  String? projectId,
  List<ChecklistItem> checklist = const <ChecklistItem>[],
  bool archived = false,
  bool trashed = false,
  bool cancelled = false,
}) =>
    TaskEntities(
      id: id,
      complete: complete,
      priority: Priority.medium,
      task: TaskData(
        title: id,
        dateTime: planned ?? deadline ?? DateTime(2026),
      ),
      metadata: TaskMetadata(
        plannedAt: planned,
        deadline: deadline,
        dateless: planned == null && deadline == null,
        completedAt: completedAt,
        completedBy: completedBy,
        projectId: projectId,
        checklist: checklist,
        archived: archived,
        trashed: trashed,
        cancelled: cancelled,
      ),
    );

void main() {
  final now = DateTime(2026, 1, 10, 12);

  group('analytics planned, due and completed', () {
    test('counts planned, due and completed separately in the range', () {
      final report = calculateTaskAnalyticsReport(
        [
          buildTask('planned', planned: DateTime(2026, 1, 9)),
          buildTask('due', deadline: DateTime(2026, 1, 10)),
          buildTask(
            'completed',
            planned: DateTime(2025, 12, 1),
            complete: true,
            completedAt: DateTime(2026, 1, 10, 9),
          ),
          buildTask('outside', planned: DateTime(2025, 12, 1)),
        ],
        now: now,
        days: 7,
      );
      expect(report.planned, 1);
      expect(report.due, 1);
      expect(report.completed, 1);
      expect(report.open, 3);
    });

    test('completion chart uses the recorded completion day', () {
      final report = calculateTaskAnalyticsReport(
        [
          buildTask(
            'done',
            planned: DateTime(2026, 1, 1),
            complete: true,
            completedAt: DateTime(2026, 1, 9, 20),
          ),
        ],
        now: now,
        days: 10,
      );
      expect(report.completed, 1);
      expect(report.completionByDay.length, 10);
      final jan9 = report.completionByDay.lastWhere(
        (bucket) => bucket.day == DateTime(2026, 1, 9),
      );
      expect(jan9.count, 1);
      final jan1 = report.completionByDay.firstWhere(
        (bucket) => bucket.day == DateTime(2026, 1, 1),
      );
      expect(jan1.count, 0);
    });

    test('legacy completed tasks are unknown and never dated', () {
      final report = calculateTaskAnalyticsReport(
        [
          buildTask(
            'legacy',
            planned: DateTime(2026, 1, 9),
            complete: true,
          ),
        ],
        now: now,
        days: 7,
      );
      expect(report.completed, 0);
      expect(report.unknownCompleted, 1);
      expect(report.streak, 0);
      expect(
        report.completionByDay.every((bucket) => bucket.count == 0),
        isTrue,
      );
    });

    test('streak counts consecutive recorded completion days', () {
      final report = calculateTaskAnalyticsReport(
        [
          buildTask(
            'today',
            complete: true,
            completedAt: DateTime(2026, 1, 10, 8),
          ),
          buildTask(
            'yesterday',
            complete: true,
            completedAt: DateTime(2026, 1, 9, 8),
          ),
          buildTask(
            'gap',
            complete: true,
            completedAt: DateTime(2026, 1, 7, 8),
          ),
        ],
        now: now,
        days: 4,
      );
      expect(report.streak, 2);
    });

    test('a streak may end yesterday', () {
      final report = calculateTaskAnalyticsReport(
        [
          buildTask(
            'yesterday',
            complete: true,
            completedAt: DateTime(2026, 1, 9, 8),
          ),
        ],
        now: now,
        days: 3,
      );
      expect(report.streak, 1);
    });

    test('aggregates actors without ranking members', () {
      final report = calculateTaskAnalyticsReport(
        [
          buildTask(
            'a',
            complete: true,
            completedBy: 'alice',
            completedAt: DateTime(2026, 1, 10),
          ),
          buildTask(
            'b',
            complete: true,
            completedBy: 'bob',
            completedAt: DateTime(2026, 1, 10),
          ),
        ],
        now: now,
        days: 7,
      );
      expect(report.completed, 2);
      expect(report.completionByDay.last.count, 2);
    });

    test('project scope only counts the requested project', () {
      final report = calculateTaskAnalyticsReport(
        [
          buildTask('a', projectId: 'p', planned: DateTime(2026, 1, 10)),
          buildTask('b', projectId: 'q', planned: DateTime(2026, 1, 10)),
        ],
        now: now,
        days: 7,
        projectId: 'p',
      );
      expect(report.planned, 1);
      expect(report.open, 1);
    });
  });

  group('templates', () {
    test('a template copies reusable fields without history or completion', () {
      final source = buildTask(
        'source',
        planned: DateTime(2026, 1, 1),
        complete: true,
        completedAt: DateTime(2026, 1, 5),
        projectId: 'p',
        checklist: [
          const ChecklistItem(id: 'r', title: 'Step', required: true, done: true),
        ],
      );
      final template = TaskTemplate.fromTask('tpl', source);
      final fresh = instantiateTemplate(template, dateless: true);
      expect(fresh.complete, isFalse);
      expect(fresh.metadata.history, isEmpty);
      expect(fresh.metadata.completedAt, isNull);
      expect(fresh.metadata.templateId, 'tpl');
      expect(fresh.metadata.checklist.single.done, isFalse);
    });

    test('template JSON round-trips and keeps no lifecycle fields', () {
      const template = TaskTemplate(
        id: 'tpl',
        title: 'Weekly review',
        priority: Priority.high,
        checklist: [
          ChecklistItem(id: 'r', title: 'Review', required: true, done: true),
        ],
        projectId: 'p',
        tagIds: ['tag'],
      );
      final json = template.toJson();
      expect(json.containsKey('history'), isFalse);
      expect(json.containsKey('completedAt'), isFalse);
      expect(TaskTemplate.fromJson(json), template);
    });

    test('a stored template round-trips through the journal payload', () {
      final stored = StoredTemplate(
        DateTime(2026, 1, 1),
        const TaskTemplate(id: 'tpl', title: 'Reusable'),
      );
      expect(StoredTemplate.fromJson(stored.date, stored.toJson()), stored);
    });

    test('instantiating with a default project keeps checklist open', () {
      final stored = StoredTemplate(
        DateTime(2026, 1, 1),
        const TaskTemplate(
          id: 'tpl',
          title: 'Reusable',
          checklist: [
            ChecklistItem(id: 'r', title: 'Step', done: true),
          ],
        ),
      );
      final fresh = instantiatePersonalTemplate(stored, projectId: 'p');
      expect(fresh.metadata.projectId, 'p');
      expect(fresh.metadata.dateless, isTrue);
      expect(fresh.metadata.checklist.single.done, isFalse);
      expect(openChecklist(fresh.metadata.checklist).single.done, isFalse);
    });
  });

  group('personal projects', () {
    test('project identity is normalized from the display name', () {
      expect(projectIdFromName('  Spring  Cleanup '), 'spring-cleanup');
      expect(projectIdFromName('***'), 'project');
      expect(projectIdFromName('A/B'), 'a-b');
    });

    test('project summary excludes hidden tasks and archived projects', () {
      final projects = [
        PersonalProject(DateTime(2026), id: 'p', name: 'Personal'),
        PersonalProject(
          DateTime(2026),
          id: 'old',
          name: 'Old',
          archived: true,
        ),
      ];
      final tasks = [
        buildTask('open', projectId: 'p', planned: DateTime(2026, 1, 8)),
        buildTask('hidden', projectId: 'p', trashed: true),
        buildTask(
          'done',
          projectId: 'p',
          planned: DateTime(2026, 1, 9),
          complete: true,
        ),
        buildTask('cancelled', projectId: 'p', cancelled: true),
      ];
      final summaries = summarizeProjects(tasks, projects: projects, now: now);
      expect(summaries.length, 1);
      expect(summaries.single.project.id, 'p');
      expect(summaries.single.tasks.map((task) => task.id), ['open', 'done']);
      expect(summaries.single.progress.total, 3);
      expect(summaries.single.progress.done, 1);
      expect(summaries.single.progress.cancelled, 1);
      expect(summaries.single.progress.denominator, 2);
    });

    test('archived projects can be included explicitly', () {
      final summaries = summarizeProjects(
        [buildTask('a', projectId: 'old')],
        projects: [
          PersonalProject(
            DateTime(2026),
            id: 'old',
            name: 'Old',
            archived: true,
          ),
        ],
        now: now,
        includeArchived: true,
      );
      expect(summaries.single.project.archived, isTrue);
      expect(summaries.single.progress.total, 1);
    });

    test('project JSON round-trips', () {
      final project = PersonalProject(
        DateTime(2026, 1, 1),
        id: 'p',
        name: 'Personal',
      );
      expect(PersonalProject.fromJson(project.date, project.toJson()), project);
    });
  });

  test('focus can be scoped to one personal project', () {
    final overdue = buildTask(
      'p',
      projectId: 'p',
      deadline: DateTime(2026, 1, 9),
    );
    final other = buildTask(
      'q',
      projectId: 'q',
      deadline: DateTime(2026, 1, 9),
    );
    final entries = focusTasks([overdue, other], now, projectId: 'p');
    expect(entries.map((entry) => entry.task.id), ['p']);
    expect(entries.single.reason, FocusReason.overdue);
  });

  test('open personal task helper ignores done, cancelled and hidden work', () {
    expect(isOpenPersonalTask(buildTask('open')), isTrue);
    expect(
      isOpenPersonalTask(buildTask('done', complete: true)),
      isFalse,
    );
    expect(isOpenPersonalTask(buildTask('hidden', archived: true)), isFalse);
    expect(
      isOpenPersonalTask(
        buildTask('cancelled', cancelled: true),
      ),
      isFalse,
    );
  });

  test('personal project registry maps lifecycle status separately', () {
    final task = buildTask('a', cancelled: true);
    expect(task.status, TaskStatus.cancelled);
    expect(task.metadata.completedAt, isNull);
  });
}
