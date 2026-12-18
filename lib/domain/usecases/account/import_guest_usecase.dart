import 'package:injectable/injectable.dart';
import 'package:task_management/core/utils/usecase.dart';
import 'package:task_management/domain/entities/account/account_session.dart';

/// Copies device-only guest tasks into the personal account.
///
/// Ownership stays with the session boundary: only provably guest-owned tasks
/// are imported, and the returned count is what actually moved.
@singleton
class ImportGuestTasksUsecase implements Usecase<int, AccountSessionView> {
  const ImportGuestTasksUsecase();

  @override
  Future<int> call({AccountSessionView? params}) => params!.importGuest();
}
