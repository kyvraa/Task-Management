import 'package:task_management/domain/entities/account/account_session.dart';

/// Session lifecycle operations used by bootstrap and presentation.
abstract interface class AccountSessionService {
  /// The currently active session, or null before authentication resolves.
  AccountSessionView? get current;

  /// Opens device-only storage before mounting views.
  Future<void> open();

  /// Starts observing authentication changes.
  void start();

  /// Switches to personal or workspace scope.
  void select(String? team);
}

/// Holds the session service bound by the composition root.
abstract final class AccountSessionScope {
  /// The bound service; assign once before the app mounts.
  static AccountSessionService? service;

  /// Returns the bound service or throws when bootstrap did not bind one.
  static AccountSessionService get instance {
    final service = AccountSessionScope.service;
    if (service == null) {
      throw StateError('Account session service is not bound');
    }
    return service;
  }
}
