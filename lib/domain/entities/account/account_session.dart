import 'package:task_management/domain/entities/task/ownership.dart';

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
  Future<void> login(
    String email,
    String password,
    bool register, {
    String? displayName,
  });

  /// Sends a password-reset link to [email].
  Future<void> requestPasswordReset(String email);

  /// Sends or resends the verification email for the active login.
  Future<void> sendEmailVerification();

  /// Reloads the active login and reports whether its email is verified.
  Future<bool> refreshEmailVerification();

  /// Whether the active login has a verified email address.
  bool get emailVerified;

  /// Language code stored on this device.
  String get languageCode;

  /// Persists [code] as the device language preference.
  Future<void> setLanguage(String code);

  /// Ends the current authenticated session.
  Future<void> logout();

  /// Removes the current login.
  Future<void> deleteLogin();

  /// Lists workspaces with confirmed membership.
  Future<Map<String, bool>> teams();

  /// Leaves or deletes a workspace membership.
  Future<void> remove(String team, bool delete);

  /// Copies device-only tasks into the personal account and returns the count.
  Future<int> importGuest();

  /// Moves a personal task into a workspace.
  Future<void> move(String id, String team);

  /// Display name shown in profile, or the account label when unset.
  String get displayName;

  /// Updates the display name (account profile, or device-local for guest).
  Future<void> updateDisplayName(String name);

  /// Deletes device-only guest data (tasks and activity), keeping settings.
  Future<void> clearLocalGuestData();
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
