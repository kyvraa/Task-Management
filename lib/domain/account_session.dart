import 'package:task_management/domain/task/ownership.dart';

/// Account identity and writable scope exposed to presentation.
abstract interface class AccountSessionView {
  /// The list or workspace boundary used for reads and writes.
  TaskSpace get space;

  /// Human-readable account or guest label.
  String get label;

  /// Latest synchronization status text.
  String get status;

  /// Emits synchronization status changes.
  Stream<String> get statusChanges;

  /// Authenticates with an existing account or creates one.
  Future<void> login(String email, String password, bool register);

  /// Ends the current authenticated session.
  Future<void> logout();

  /// Removes the current login.
  Future<void> deleteLogin();

  /// Lists workspaces with confirmed membership.
  Future<Map<String, bool>> teams();

  /// Leaves or deletes a workspace membership.
  Future<void> remove(String team, bool delete);

  /// Copies device-only tasks into the personal account.
  Future<void> importGuest();

  /// Moves a personal task into a workspace.
  Future<void> move(String id, String team);
}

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
