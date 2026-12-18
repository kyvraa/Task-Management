import 'dart:async';
import 'package:injectable/injectable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/domain/entities/pomodoro/pomodoro.dart';
import 'package:task_management/presentation/viewmodel/productivity/controller.dart';

/// Coordinates live pomodoro and writes.
@injectable
class PomodoroCubit extends JournalCubit<Session> {
  final PomodoroRepository repository;
  PomodoroCubit(this.repository) : super(repository);

  /// Records a new entry.
  Future<void> save(Session item) => write(repository.save(item));
}

/// Countdown persists across page navigation.
class FocusCubit extends Cubit<int> {
  final PomodoroCubit _journal;
  Cycle _cycle = const Cycle();
  Timer? _timer;
  String? _task;
  FocusCubit(this._journal) : super(const Cycle().minutes * 60);

  /// Current phase.
  Cycle get cycle => _cycle;

  /// Selected task.
  String? get task => _task;

  /// Whether a deadline is active.
  bool get running => _timer != null;

  /// Starts or pauses the current phase.
  void toggle(String? id) {
    if (running) {
      _stop();
      return;
    }
    _task = id;
    final end = DateTime.now().add(Duration(seconds: state));
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final left = (end.difference(DateTime.now()).inMilliseconds / 1000)
          .ceil();
      if (left > 0) {
        emit(left);
        return;
      }
      _stop();
      if (!_cycle.resting) _journal.save(Session(end, _task));
      _cycle = _cycle.next;
      emit(_cycle.minutes * 60);
    });
  }

  /// Skips the current interval without recording a session.
  void skip() {
    _cycle = _cycle.next;
    reset();
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  /// Restarts this phase without logging it.
  void reset() {
    _stop();
    emit(_cycle.minutes * 60);
  }

  @override
  Future<void> close() {
    _stop();
    return super.close();
  }
}
