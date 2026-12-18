import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:task_management/domain/entities/analytics/task_analytics.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/repositories/cache/derived_cache_repository.dart';
import 'package:task_management/domain/usecases/analytics/calculate_analytics_usecase.dart';

/// Analytics report window published to the insights view.
typedef AnalyticsState = ({TaskAnalyticsReport? report, int days});

/// Runs the analytics usecase and forwards the report as state.
///
/// Reports are derived aggregates, so they are cached in SQLite for six
/// hours under a fingerprint of the task snapshot. Any task mutation
/// changes the fingerprint (and guest mutations also invalidate the
/// `analytics:` prefix), so a stale report is never served.
@injectable
class AnalyticsCubit extends Cubit<AnalyticsState> {
  final CalculateTaskAnalyticsUsecase _calculate;
  final DerivedCacheRepository? _cache;

  AnalyticsCubit([
    CalculateTaskAnalyticsUsecase? calculate,
    DerivedCacheRepository? cache,
  ]) : _calculate = calculate ?? const CalculateTaskAnalyticsUsecase(),
       _cache = cache,
       super((report: null, days: 7));

  String? _key;

  /// Cache lifetime for a derived analytics report.
  static const cacheTtl = Duration(hours: 6);

  /// Loads the report for [tasks] over [days]; identical inputs are ignored
  /// so the view can call this during build.
  Future<void> load(List<TaskEntities> tasks, {int days = 7}) async {
    final now = DateTime.now();
    final fingerprint = _fingerprint(tasks);
    final key = '$days-${now.year}-${now.month}-${now.day}-$fingerprint';
    if (_key == key) return;
    _key = key;
    final cacheKey = 'analytics:v1:$key';
    final cached = await _cache?.read(cacheKey);
    if (cached != null) {
      if (isClosed || _key != key) return;
      emit((report: TaskAnalyticsReport.fromJson(cached), days: days));
      return;
    }
    final report = await _calculate(
      params: (tasks: tasks, now: now, days: days, projectId: null),
    );
    await _cache?.write(cacheKey, report.toJson(), ttl: cacheTtl);
    if (isClosed || _key != key) return;
    emit((report: report, days: days));
  }

  /// Stable hash of the fields a report depends on; contains no task text.
  String _fingerprint(List<TaskEntities> tasks) {
    final parts = [
      for (final task in tasks)
        '${task.id}:${task.complete}:${task.metadata.revision}:'
            '${task.metadata.history.length}:${task.metadata.archived}:'
            '${task.metadata.trashed}:${task.metadata.completedAt?.millisecondsSinceEpoch}',
    ]..sort();
    var hash = 0x811c9dc5;
    for (final unit in parts.join(',').codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16);
  }
}
