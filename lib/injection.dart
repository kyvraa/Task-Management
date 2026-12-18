import 'package:task_management/domain/eisenhower.dart';
import 'package:task_management/data/eisenhower_repository.dart';
import 'package:task_management/presentation/eisenhower/controller.dart';
import 'package:task_management/domain/kanban.dart';
import 'package:task_management/data/kanban_repository.dart';
import 'package:task_management/presentation/kanban/controller.dart';
import 'package:task_management/domain/notes.dart';
import 'package:task_management/data/notes_repository.dart';
import 'package:task_management/presentation/notes/controller.dart';
import 'package:task_management/domain/goals.dart';
import 'package:task_management/data/goals_repository.dart';
import 'package:task_management/presentation/goals/controller.dart';
import 'package:task_management/domain/habits.dart';
import 'package:task_management/data/habits_repository.dart';
import 'package:task_management/presentation/habits/controller.dart';
import 'package:task_management/domain/pomodoro.dart';
import 'package:task_management/data/pomodoro_repository.dart';
import 'package:task_management/presentation/pomodoro/controller.dart';
import 'package:get_it/get_it.dart';
import 'package:task_management/data/datasource/services.dart';
import 'package:task_management/data/repository/tasks_repo_impl.dart';
import 'package:task_management/domain/repository/tasks_repository.dart';
import 'package:task_management/domain/usecase/add_usecase.dart';
import 'package:task_management/domain/usecase/delete_usecase.dart';
import 'package:task_management/domain/usecase/get_usecase.dart';
import 'package:task_management/domain/usecase/update_usecase.dart';
import 'package:task_management/presentation/task/bloc/export.dart';

final ls = GetIt.instance;

/// Registers task services, use cases and the task BLoC.
Future<void> injectionInit() async {
  ls.registerLazySingleton<PomodoroRepository>(() => FirestorePomodoro());
  ls.registerFactory<PomodoroCubit>(() => PomodoroCubit(ls()));
  ls.registerLazySingleton<HabitsRepository>(() => FirestoreHabits());
  ls.registerFactory<HabitsCubit>(() => HabitsCubit(ls()));
  ls.registerLazySingleton<GoalsRepository>(() => FirestoreGoals());
  ls.registerFactory<GoalsCubit>(() => GoalsCubit(ls()));
  ls.registerLazySingleton<NotesRepository>(() => FirestoreNotes());
  ls.registerFactory<NotesCubit>(() => NotesCubit(ls()));
  ls.registerLazySingleton<KanbanRepository>(() => FirestoreKanban(ls()));
  ls.registerFactory<KanbanCubit>(() => KanbanCubit(ls()));
  ls.registerLazySingleton<EisenhowerRepository>(
    () => FirestoreEisenhower(ls()),
  );
  ls.registerFactory<EisenhowerCubit>(() => EisenhowerCubit(ls()));
  ls.registerSingleton<DataServices>(DataServices());

  ls.registerSingleton<TaskRepository>(TasksRepositoryImpl(ls()));

  ls.registerSingleton<AddTaskUsecaseImpl>(AddTaskUsecaseImpl(ls()));
  ls.registerSingleton<UpdateTaskUsecaseImpl>(UpdateTaskUsecaseImpl(ls()));
  ls.registerSingleton<DeleteTaskUsecaseImpl>(DeleteTaskUsecaseImpl(ls()));
  ls.registerSingleton<GetTaskUsecaseImpl>(GetTaskUsecaseImpl(ls()));

  ls.registerFactory<TaskBloc>(() => TaskBloc(ls(), ls(), ls(), ls()));
}
