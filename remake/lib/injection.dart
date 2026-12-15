import 'package:get_it/get_it.dart';
import 'package:remake/data/datasource/services.dart';
import 'package:remake/data/repository/tasks_repo_impl.dart';
import 'package:remake/domain/repository/tasks_repository.dart';
import 'package:remake/domain/usecase/add_usecase.dart';
import 'package:remake/domain/usecase/delete_usecase.dart';
import 'package:remake/domain/usecase/get_usecase.dart';
import 'package:remake/domain/usecase/update_usecase.dart';
import 'package:remake/presentation/task/bloc/export.dart';

final ls = GetIt.instance;

/// Registers task services, use cases and the task BLoC.
Future<void> injectionInit() async {
  ls.registerSingleton<DataServices>(
      DataServices());

  ls.registerSingleton<TaskRepository>(TasksRepositoryImpl(
      ls()));

  ls.registerSingleton<AddTaskUsecaseImpl>(AddTaskUsecaseImpl(ls()));
  ls.registerSingleton<UpdateTaskUsecaseImpl>(UpdateTaskUsecaseImpl(ls()));
  ls.registerSingleton<DeleteTaskUsecaseImpl>(DeleteTaskUsecaseImpl(ls()));
  ls.registerSingleton<GetTaskUsecaseImpl>(GetTaskUsecaseImpl(ls()));

  ls.registerFactory<TaskBloc>(() => TaskBloc(ls(), ls(), ls(), ls()));
}
