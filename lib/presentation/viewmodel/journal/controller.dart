import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_management/domain/entities/activity/activity.dart';
import 'package:task_management/domain/repositories/activity/activity_repository.dart';

/// Live journal and synchronization feedback.
typedef JournalState<T> = ({Map<String, T>? items, String? error});

/// Synchronizes journal changes across routes.
class JournalCubit<T extends Entry> extends Cubit<JournalState<T>> {
  final ActivityRepository<T> _store;
  late final StreamSubscription<Map<String, T>> _subscription;
  JournalCubit(this._store) : super((items: null, error: null)) {
    _subscription = _store.watch().listen(
      (items) => emit((items: items, error: null)),
      onError: (Object e) =>
          emit((items: state.items, error: 'Could not load activity')),
    );
  }

  /// Reports failed writes alongside the current list.
  Future<void> write(Future<void> operation) async {
    try {
      await operation;
    } catch (_) {
      if (!isClosed) {
        emit((items: state.items, error: 'Could not save activity'));
      }
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}
