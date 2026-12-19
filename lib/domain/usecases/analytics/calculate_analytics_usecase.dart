import 'package:injectable/injectable.dart';
import 'package:dayline/core/utils/usecase.dart';
import 'package:dayline/domain/entities/analytics/task_analytics.dart';
import 'package:dayline/domain/entities/task/task_entities.dart';

/// Parameters for the analytics report window.
typedef AnalyticsParams = ({
  Iterable<TaskEntities> tasks,
  DateTime now,
  int days,
  String? projectId,
});

/// Builds the planned/due/completed analytics report for one window.
@singleton
class CalculateTaskAnalyticsUsecase
    implements Usecase<TaskAnalyticsReport, AnalyticsParams> {
  const CalculateTaskAnalyticsUsecase();

  @override
  Future<TaskAnalyticsReport> call({AnalyticsParams? params}) async {
    final p = params!;
    return calculateTaskAnalyticsReport(
      p.tasks,
      now: p.now,
      days: p.days,
      projectId: p.projectId,
    );
  }
}
