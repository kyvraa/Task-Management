import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'dart:async';
import 'package:task_management/core/error/datastate.dart';
import 'package:task_management/domain/repositories/task/tasks_repository.dart';
import 'package:task_management/domain/usecases/task/add_usecase.dart';
import 'package:task_management/domain/usecases/task/update_usecase.dart';
import 'package:task_management/domain/usecases/task/delete_usecase.dart';
import 'package:task_management/domain/usecases/task/get_usecase.dart';
import 'package:task_management/presentation/viewmodel/task/task_bloc.dart';
import 'package:task_management/presentation/viewmodel/task/task_event.dart';
import 'package:task_management/presentation/viewmodel/task/task_state.dart';

/// Supplies controlled task updates for BLoC tests.
class FakeRepository implements TaskRepository {
  // Broadcast: tearDown awaits close(), and a single-subscription
  // controller's close future never completes without a listener, which
  // hung every test that never dispatched GetTasksEvents.
  final snapshots = StreamController<List<TaskEntities>>.broadcast();
  DataState<void> result = const DataSuccess<void>(null);
  Object? input;
  int watches = 0;
  @override
  Future<DataState<void>> addTask(TaskEntities data) async { input = data; return result; }
  @override
  Future<DataState<void>> updateTask(TaskEntities data) async { input = data; return result; }
  @override
  Future<DataState<void>> deleteTask(String id) async { input = id; return result; }
  @override
  Future<DataState<void>> restoreTask(String id) async { input = id; return result; }
  @override
  Stream<List<TaskEntities>> getTasks() { watches++; return snapshots.stream; }
}
/// Tests task bloc behavior.
void main() {
  late FakeRepository repo;
  late TaskBloc bloc;
  final task = TaskEntities(priority: Priority.high,
    task: TaskData(title: 'Task', dateTime: DateTime.utc(2026)));
  setUp(() {
    repo = FakeRepository();
    bloc = TaskBloc(AddTaskUsecaseImpl(repo), GetTaskUsecaseImpl(repo),
      DeleteTaskUsecaseImpl(repo), UpdateTaskUsecaseImpl(repo));
  });
  tearDown(() async { await bloc.close(); await repo.snapshots.close(); });
  test('usecases forward inputs and preserve repository results', () async {
    expect(await AddTaskUsecaseImpl(repo)(params: task), same(repo.result));
    expect(repo.input, same(task));
    expect(await UpdateTaskUsecaseImpl(repo)(params: task), same(repo.result));
    expect(repo.input, same(task));
    expect(await DeleteTaskUsecaseImpl(repo)(params: 'id'), same(repo.result));
    expect(repo.input, 'id');
  });
  test('add validation rejects missing and empty titles', () {
    final add = AddTaskUsecaseImpl(repo);
    expect(() => add(), throwsException);
    expect(() => add(params: TaskEntities(priority: Priority.low,
      task: TaskData(title: '', dateTime: DateTime.utc(2026)))), throwsException);
    expect(repo.input, isNull);
  });
  for (final operation in ['add', 'update', 'delete']) {
    for (final fails in [false, true]) {
      test('$operation emits loading then ${fails ? 'failure' : 'success'}', () async {
        if (fails) repo.result = const DataFailed<void>('failed');
        final check = expectLater(bloc.stream, emitsInOrder([
          isA<TaskLoading>(), fails ? isA<TaskFailed>().having((s) => s.err, 'error', 'failed') : isA<TaskOperation>(),
        ]));
        bloc.add(operation == 'add' ? AddTasksEvents(task: task) :
          operation == 'update' ? UpdateTasksEvemts(update: task) : const DeleteTasksEvents(id: 'id'));
        await check;
        expect(repo.input, operation == 'delete' ? 'id' : same(task));
        expect(repo.watches, 0);
      });
    }
  }
  test('get delivers data, empty lists, errors and recovery; close cancels', () async {
    final loading = bloc.stream.firstWhere((s) => s is TaskLoading);
    bloc.add(GetTasksEvents());
    await loading;
    final check = expectLater(bloc.stream, emitsInOrder([
      TaskSuccess(task: [task]), const TaskSuccess(task: []), isA<TaskFailed>(), TaskSuccess(task: [task]),
    ]));
    repo.snapshots.add([task]);
    repo.snapshots.add([]);
    repo.snapshots.addError(StateError('read failed'));
    repo.snapshots.add([task]);
    await check;
    expect(repo.watches, 1);
    await bloc.close();
    expect(repo.snapshots.hasListener, isFalse);
  });
}
