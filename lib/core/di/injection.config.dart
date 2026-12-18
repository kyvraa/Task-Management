// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:task_management/data/datasources/remote/notifications.dart' as _i911;
import 'package:task_management/data/datasources/remote/services.dart' as _i74;
import 'package:task_management/data/repositories/reminders/reminder_preferences_store.dart' as _i912;
import 'package:task_management/data/repositories/collaboration/collaboration_repository.dart' as _i1201;
import 'package:task_management/data/repositories/planning/planning_repository.dart' as _i1301;
import 'package:task_management/data/repositories/projects/personal_projects_repository.dart' as _i920;
import 'package:task_management/data/repositories/templates/task_templates_repository.dart' as _i921;
import 'package:task_management/data/repositories/eisenhower/eisenhower_repository.dart' as _i808;
import 'package:task_management/data/repositories/goals/goals_repository.dart' as _i431;
import 'package:task_management/data/repositories/habits/habits_repository.dart' as _i938;
import 'package:task_management/data/repositories/kanban/kanban_repository.dart' as _i694;
import 'package:task_management/data/repositories/notes/notes_repository.dart' as _i336;
import 'package:task_management/data/repositories/pomodoro/pomodoro_repository.dart' as _i1010;
import 'package:task_management/data/repositories/task/tasks_repo_impl.dart' as _i505;
import 'package:task_management/domain/entities/eisenhower/eisenhower.dart' as _i1032;
import 'package:task_management/domain/entities/goals/goals.dart' as _i376;
import 'package:task_management/domain/entities/habits/habits.dart' as _i757;
import 'package:task_management/domain/entities/kanban/kanban.dart' as _i737;
import 'package:task_management/domain/entities/notes/notes.dart' as _i642;
import 'package:task_management/domain/entities/pomodoro/pomodoro.dart' as _i324;
import 'package:task_management/domain/repositories/task/tasks_repository.dart'
    as _i95;
import 'package:task_management/domain/services/reminder_preferences.dart'
    as _i913;
import 'package:task_management/domain/entities/task/personal_projects.dart' as _i922;
import 'package:task_management/domain/entities/workspace/collaboration_snapshot.dart' as _i1202;
import 'package:task_management/domain/entities/workspace/planning_snapshot.dart' as _i1302;
import 'package:task_management/domain/usecases/task/add_usecase.dart' as _i20;
import 'package:task_management/domain/usecases/task/delete_usecase.dart' as _i529;
import 'package:task_management/domain/usecases/task/get_usecase.dart' as _i368;
import 'package:task_management/domain/usecases/task/update_usecase.dart' as _i1001;
import 'package:task_management/domain/usecases/workspace/accept_invite_usecase.dart' as _i2101;
import 'package:task_management/domain/usecases/workspace/add_comment_usecase.dart' as _i2102;
import 'package:task_management/domain/usecases/workspace/apply_handover_usecase.dart' as _i2103;
import 'package:task_management/domain/usecases/workspace/assign_task_usecase.dart' as _i2104;
import 'package:task_management/domain/usecases/workspace/manage_task_watcher_usecase.dart' as _i2105;
import 'package:task_management/domain/usecases/workspace/plan_handover_usecase.dart' as _i2106;
import 'package:task_management/domain/usecases/workspace/revoke_invite_usecase.dart' as _i2107;
import 'package:task_management/domain/usecases/planning/create_milestone_usecase.dart' as _i2108;
import 'package:task_management/domain/usecases/planning/task_dependency_usecase.dart' as _i2109;
import 'package:task_management/domain/usecases/planning/transition_milestone_usecase.dart' as _i2110;
import 'package:task_management/domain/usecases/task/apply_template_usecase.dart' as _i2111;
import 'package:task_management/domain/usecases/task/skip_recurrence_occurrence_usecase.dart' as _i2112;
import 'package:task_management/domain/usecases/task/toggle_checklist_usecase.dart' as _i2113;
import 'package:task_management/domain/usecases/task/transition_task_usecase.dart' as _i2114;
import 'package:task_management/domain/usecases/account/import_guest_usecase.dart' as _i2115;
import 'package:task_management/domain/usecases/analytics/calculate_analytics_usecase.dart' as _i2116;
import 'package:task_management/presentation/viewmodel/eisenhower/controller.dart'
    as _i323;
import 'package:task_management/presentation/viewmodel/goals/controller.dart' as _i745;
import 'package:task_management/presentation/viewmodel/habits/controller.dart' as _i395;
import 'package:task_management/presentation/viewmodel/kanban/controller.dart' as _i713;
import 'package:task_management/presentation/viewmodel/notes/controller.dart' as _i351;
import 'package:task_management/presentation/viewmodel/pomodoro/controller.dart' as _i560;
import 'package:task_management/presentation/viewmodel/projects/controller.dart' as _i923;
import 'package:task_management/presentation/viewmodel/workspace/controller.dart' as _i1203;
import 'package:task_management/presentation/viewmodel/planning/controller.dart' as _i1303;
import 'package:task_management/presentation/viewmodel/task/task_bloc.dart' as _i870;
import 'package:task_management/presentation/viewmodel/analytics/controller.dart'
    as _i2201;
import 'package:task_management/presentation/viewmodel/account/controller.dart'
    as _i2202;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    gh.singleton<_i74.DataServices>(() => _i74.DataServices());
    gh.singleton<_i911.LocalReminderService>(
        () => _i911.LocalReminderService());
    gh.singleton<_i913.ReminderPreferencesRepository>(
        () => _i912.ReminderPreferencesStore());
    gh.lazySingleton<_i757.HabitsRepository>(() => _i938.FirestoreHabits());
    gh.factory<_i395.HabitsCubit>(
        () => _i395.HabitsCubit(gh<_i757.HabitsRepository>()));
    gh.lazySingleton<_i376.GoalsRepository>(() => _i431.FirestoreGoals());
    gh.singleton<_i95.TaskRepository>(
        () => _i505.TasksRepositoryImpl(gh<_i74.DataServices>()));
    gh.singleton<_i20.AddTaskUsecaseImpl>(
        () => _i20.AddTaskUsecaseImpl(gh<_i95.TaskRepository>()));
    gh.singleton<_i529.DeleteTaskUsecaseImpl>(
        () => _i529.DeleteTaskUsecaseImpl(gh<_i95.TaskRepository>()));
    gh.singleton<_i368.GetTaskUsecaseImpl>(
        () => _i368.GetTaskUsecaseImpl(gh<_i95.TaskRepository>()));
    gh.singleton<_i1001.UpdateTaskUsecaseImpl>(
        () => _i1001.UpdateTaskUsecaseImpl(gh<_i95.TaskRepository>()));
    gh.lazySingleton<_i642.NotesRepository>(() => _i336.FirestoreNotes());
    gh.factory<_i870.TaskBloc>(() => _i870.TaskBloc(
          gh<_i20.AddTaskUsecaseImpl>(),
          gh<_i368.GetTaskUsecaseImpl>(),
          gh<_i529.DeleteTaskUsecaseImpl>(),
          gh<_i1001.UpdateTaskUsecaseImpl>(),
          transition: gh<_i2114.TransitionTaskUsecase>(),
          toggleChecklist: gh<_i2113.ToggleChecklistItemUsecase>(),
          skipOccurrence: gh<_i2112.SkipRecurrenceOccurrenceUsecase>(),
        ));
    gh.factory<_i2201.AnalyticsCubit>(() => _i2201.AnalyticsCubit(
          gh<_i2116.CalculateTaskAnalyticsUsecase>(),
        ));
    gh.factory<_i2202.AccountCubit>(() => _i2202.AccountCubit(
          gh<_i2115.ImportGuestTasksUsecase>(),
        ));
    gh.lazySingleton<_i324.PomodoroRepository>(
        () => _i1010.FirestorePomodoro());
    gh.factory<_i351.NotesCubit>(
        () => _i351.NotesCubit(gh<_i642.NotesRepository>()));
    gh.lazySingleton<_i1032.EisenhowerRepository>(
        () => _i808.FirestoreEisenhower(gh<_i74.DataServices>()));
    gh.factory<_i745.GoalsCubit>(
        () => _i745.GoalsCubit(gh<_i376.GoalsRepository>()));
    gh.factory<_i560.PomodoroCubit>(
        () => _i560.PomodoroCubit(gh<_i324.PomodoroRepository>()));
    gh.lazySingleton<_i737.KanbanRepository>(
        () => _i694.FirestoreKanban(gh<_i74.DataServices>()));
    gh.factory<_i323.EisenhowerCubit>(
        () => _i323.EisenhowerCubit(gh<_i1032.EisenhowerRepository>()));
    gh.factory<_i713.KanbanCubit>(
        () => _i713.KanbanCubit(gh<_i737.KanbanRepository>()));
    gh.lazySingleton<_i922.PersonalProjectRepository>(
        () => _i920.FirestorePersonalProjects());
    gh.lazySingleton<_i922.TaskTemplateRepository>(
        () => _i921.FirestoreTaskTemplates());
    gh.factory<_i923.ProjectsCubit>(
        () => _i923.ProjectsCubit(gh<_i922.PersonalProjectRepository>()));
    gh.factory<_i923.TemplatesCubit>(() => _i923.TemplatesCubit(
          gh<_i922.TaskTemplateRepository>(),
          applyTemplate: gh<_i2111.ApplyTaskTemplateUsecase>(),
        ));
    gh.lazySingleton<_i1202.CollaborationRepository>(
        () => _i1201.FirestoreCollaborationRepository());
    gh.factory<_i1203.CollaborationCubit>(() => _i1203.CollaborationCubit(
          gh<_i1202.CollaborationRepository>(),
          acceptInvite: gh<_i2101.AcceptWorkspaceInviteUsecase>(),
          revokeInvite: gh<_i2107.RevokeWorkspaceInviteUsecase>(),
          planHandover: gh<_i2106.PlanMemberHandoverUsecase>(),
          applyHandover: gh<_i2103.ApplyMemberHandoverUsecase>(),
          assignTask: gh<_i2104.AssignTaskUsecase>(),
          manageWatcher: gh<_i2105.ManageTaskWatcherUsecase>(),
          addComment: gh<_i2102.AddTaskCommentUsecase>(),
        ));
    gh.lazySingleton<_i1302.PlanningRepository>(
        () => _i1301.FirestorePlanningRepository());
    gh.factory<_i1303.PlanningCubit>(() => _i1303.PlanningCubit(
          gh<_i1302.PlanningRepository>(),
          createMilestone: gh<_i2108.CreateMilestoneUsecase>(),
          transitionMilestone: gh<_i2110.TransitionMilestoneUsecase>(),
          changeDependency: gh<_i2109.ChangeTaskDependencyUsecase>(),
          analyzeDependency: gh<_i2109.AnalyzeTaskDependencyUsecase>(),
        ));
    gh.singleton<_i2101.AcceptWorkspaceInviteUsecase>(() =>
        _i2101.AcceptWorkspaceInviteUsecase(gh<_i1202.CollaborationRepository>()));
    gh.singleton<_i2102.AddTaskCommentUsecase>(
        () => _i2102.AddTaskCommentUsecase(gh<_i1202.CollaborationRepository>()));
    gh.singleton<_i2103.ApplyMemberHandoverUsecase>(() =>
        _i2103.ApplyMemberHandoverUsecase(gh<_i1202.CollaborationRepository>()));
    gh.singleton<_i2104.AssignTaskUsecase>(
        () => const _i2104.AssignTaskUsecase());
    gh.singleton<_i2105.ManageTaskWatcherUsecase>(
        () => const _i2105.ManageTaskWatcherUsecase());
    gh.singleton<_i2106.PlanMemberHandoverUsecase>(
        () => const _i2106.PlanMemberHandoverUsecase());
    gh.singleton<_i2107.RevokeWorkspaceInviteUsecase>(() =>
        _i2107.RevokeWorkspaceInviteUsecase(gh<_i1202.CollaborationRepository>()));
    gh.singleton<_i2108.CreateMilestoneUsecase>(
        () => _i2108.CreateMilestoneUsecase(gh<_i1302.PlanningRepository>()));
    gh.singleton<_i2109.ChangeTaskDependencyUsecase>(
        () => const _i2109.ChangeTaskDependencyUsecase());
    gh.singleton<_i2109.AnalyzeTaskDependencyUsecase>(
        () => const _i2109.AnalyzeTaskDependencyUsecase());
    gh.singleton<_i2110.TransitionMilestoneUsecase>(() =>
        _i2110.TransitionMilestoneUsecase(gh<_i1302.PlanningRepository>()));
    gh.singleton<_i2111.ApplyTaskTemplateUsecase>(
        () => const _i2111.ApplyTaskTemplateUsecase());
    gh.singleton<_i2112.SkipRecurrenceOccurrenceUsecase>(
        () => const _i2112.SkipRecurrenceOccurrenceUsecase());
    gh.singleton<_i2113.ToggleChecklistItemUsecase>(
        () => const _i2113.ToggleChecklistItemUsecase());
    gh.singleton<_i2114.TransitionTaskUsecase>(
        () => const _i2114.TransitionTaskUsecase());
    gh.singleton<_i2115.ImportGuestTasksUsecase>(
        () => const _i2115.ImportGuestTasksUsecase());
    gh.singleton<_i2116.CalculateTaskAnalyticsUsecase>(
        () => const _i2116.CalculateTaskAnalyticsUsecase());
    return this;
  }
}
