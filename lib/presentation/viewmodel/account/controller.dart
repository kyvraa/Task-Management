import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/domain/usecases/account/import_guest_usecase.dart';

/// Guest import outcome published to account views.
typedef AccountState = ({
  int? importedCount,
  String? error,
});

/// Runs account actions through domain usecases.
@injectable
class AccountCubit extends Cubit<AccountState> {
  final ImportGuestTasksUsecase _importGuest;

  AccountCubit([ImportGuestTasksUsecase? importGuest])
      : _importGuest = importGuest ?? const ImportGuestTasksUsecase(),
        super((importedCount: null, error: null));

  /// Imports guest tasks into the signed-in account; returns how many moved.
  Future<int> importGuest(AccountSessionView session) async {
    try {
      final count = await _importGuest(params: session);
      if (!isClosed) emit((importedCount: count, error: null));
      return count;
    } catch (error) {
      if (!isClosed) {
        emit((importedCount: null, error: error.toString()));
      }
      rethrow;
    }
  }
}
