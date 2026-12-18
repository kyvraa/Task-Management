import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:task_management/domain/entities/analytics/task_analytics.dart';
import 'package:task_management/domain/entities/task/task_entities.dart';
import 'package:task_management/domain/usecases/analytics/calculate_analytics_usecase.dart';

/// Analytics report window published to the insights view.
typedef AnalyticsState = ({
  TaskAnalyticsReport? report,
  int days,
});

/// Runs the analytics usecase and forwards the report as state.
@injectable
class AnalyticsCubit extends Cubit<AnalyticsState> {
  final CalculateTaskAnalyticsUsecase _calculate;

  AnalyticsCubit([CalculateTaskAnalyticsUsecase? calculate])
      : _calculate = calculate ?? const CalculateTaskAnalyticsUsecase(),
        super((report: null, days: 7));

  String? _key;

  /// Recomputes the report for [tasks] over [days]; identical inputs are
  /// ignored so the view can call this during build.
  Future<void> load(List<TaskEntities> tasks, {int days = 7}) async {
    final now = DateTime.now();
    final key = '$days-${now.day}-'
        '${tasks.map((t) => '${t.id}:${t.complete}:${t.metadata.history.length}').join(',')}';
    if (_key == key) return;
    _key = key;
    final report = await _calculate(
      params: (tasks: tasks, now: now, days: days, projectId: null),
    );
    if (isClosed || _key != key) return;
    emit((report: report, days: days));
  }
}
