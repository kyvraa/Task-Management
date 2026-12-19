import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:task_management/data/datasources/local/guest_store.dart';
import 'package:task_management/domain/entities/account/account_session.dart';
import 'package:task_management/domain/entities/task/ownership.dart';
import 'package:task_management/domain/repositories/account/account_session_service.dart';

/// Device-only preference documents in Hive.
///
/// Todo data (guest tasks and activity) lives in SQLite via [GuestStore];
/// Hive only keeps small synchronous preference reads: language, profile
/// label, settings and reminder preferences.
class DeviceStore {
  static Box<String> get _box => Hive.box<String>('guest');

  /// Opens preference storage and the guest SQLite database, migrating any
  /// legacy Hive guest documents once.
  static Future<void> open() async {
    await Hive.initFlutter();
    await Hive.openBox<String>('guest');
    final guest = await GuestStore.open();
    await _migrateLegacyGuestDocuments(guest);
  }

  /// Moves Hive `tasks`/`activity` documents into SQLite exactly once.
  ///
  /// Rows already in SQLite win, so a retry after a partial migration never
  /// overwrites newer guest data. Legacy keys are deleted afterwards;
  /// preference keys in the same box are untouched.
  static Future<void> _migrateLegacyGuestDocuments(GuestStore guest) async {
    if (read('sqlite_migration')['done'] == true) return;
    final legacyTasks = read('tasks');
    final legacyActivity = read('activity');
    if (legacyTasks.isNotEmpty) {
      await guest.editTasks((rows) {
        for (final entry in legacyTasks.entries) {
          rows.putIfAbsent(
            entry.key,
            () => Map<String, dynamic>.from(entry.value as Map),
          );
        }
      });
    }
    if (legacyActivity.isNotEmpty) {
      await guest.editActivity((rows) {
        for (final entry in legacyActivity.entries) {
          rows.putIfAbsent(
            entry.key,
            () => Map<String, dynamic>.from(entry.value as Map),
          );
        }
      });
    }
    await _box.delete('tasks');
    await _box.delete('activity');
    await edit('sqlite_migration', (rows) {
      rows
        ..clear()
        ..['done'] = true;
    });
  }

  /// Reads an independent snapshot.
  static Map<String, dynamic> read(String key) =>
      jsonDecode(_box.get(key) ?? '{}');

  /// Persists a complete local change including recurring successors.
  static Future<void> edit(
    String key,
    void Function(Map<String, dynamic>) change,
  ) {
    final rows = read(key);
    change(rows);
    return _box.put(key, jsonEncode(rows));
  }

  /// Emits the current table and later changes.
  static Stream<Map<String, dynamic>> watch(String key) async* {
    yield read(key);
    await for (final _ in _box.watch(key: key)) {
      yield read(key);
    }
  }
}

/// Captured by repositories for their entire lifetime.
class AccountSession implements AccountSessionView {
  /// Active session observed by the composition root.
  static final active = ValueNotifier<AccountSession?>(null);
  @override
  final TaskSpace space;
  @override
  final String label;
  final ValueNotifier<String> _status = ValueNotifier('Connecting');
  final StreamController<String> _statusEvents =
      StreamController<String>.broadcast();
  AccountSession(this.space, this.label);
  static final _db = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  @override
  String get status => _status.value;

  @override
  bool get emailVerified => _auth.currentUser?.emailVerified ?? false;

  @override
  String get languageCode {
    try {
      final value = DeviceStore.read('language')['code'];
      if (value is String && value.isNotEmpty) return value;
    } catch (_) {
      // Fall back to the default language when device storage is unavailable.
    }
    return 'id';
  }

  @override
  Future<void> setLanguage(String code) =>
      DeviceStore.edit('language', (rows) {
        rows
          ..clear()
          ..['code'] = code;
      });

  @override
  String get displayName {
    final user = _auth.currentUser;
    final name = user?.displayName?.trim();
    if (name != null && name.isNotEmpty) return name;
    try {
      final local = DeviceStore.read('profile')['displayName'];
      if (local is String && local.trim().isNotEmpty) return local.trim();
    } catch (_) {}
    return label;
  }

  @override
  Future<void> updateDisplayName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) throw ArgumentError('Nama tidak boleh kosong');
    final user = _auth.currentUser;
    if (user != null) {
      await user.updateDisplayName(trimmed);
    }
    await DeviceStore.edit('profile', (rows) {
      rows
        ..clear()
        ..['displayName'] = trimmed;
    });
    // Refresh the active session so labels rebuild.
    if (active.value == this) select(space.workspace);
  }

  @override
  Future<void> clearLocalGuestData() => GuestStore.instance.clearGuestData();

  @override
  Stream<String> get statusChanges => _statusEvents.stream;

  /// Updates the synchronization label and notifies listeners.
  void updateStatus(String value) {
    if (_status.value == value) return;
    _status.value = value;
    _statusEvents.add(value);
  }

  /// Replaces all views on authentication changes.
  static void start() {
    _auth.authStateChanges().listen((_) => select(null));
  }

  /// Opens a personal or membership-protected list.
  static void select(String? team) {
    final user = _auth.currentUser;
    active.value = AccountSession(
      TaskSpace(user?.uid, team),
      user == null ? 'Guest · device only' : user.email ?? user.uid,
    );
  }

  /// Authenticates without importing guest data.
  @override
  Future<void> login(
    String email,
    String password,
    bool register, {
    String? displayName,
  }) async {
    if (register) {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final name = displayName?.trim();
      if (name != null && name.isNotEmpty) {
        await credential.user?.updateDisplayName(name);
      }
      await credential.user?.sendEmailVerification();
    } else {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    }
  }

  @override
  Future<void> requestPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email);

  @override
  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null || user.emailVerified) return;
    await user.sendEmailVerification();
  }

  @override
  Future<bool> refreshEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    await user.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  /// Ends the current authenticated session.
  @override
  Future<void> logout() => _auth.signOut();

  /// Removes the login. Cloud records require administrative cleanup.
  @override
  Future<void> deleteLogin() => _auth.currentUser!.delete();

  /// Returns the scoped cloud path.
  CollectionReference<Map<String, dynamic>> collection(String name) {
    final base = space.workspace == null
        ? 'users/${space.uid!}'
        : 'workspaces/${space.workspace}';
    return _db.collection('$base/$name');
  }

  /// Lists only workspaces with confirmed membership.
  @override
  Future<Map<String, bool>> teams() async {
    final result = await _db
        .collection('workspaces')
        .where('members', arrayContains: space.uid!)
        .get(const GetOptions(source: Source.server));
    return {
      for (final doc in result.docs) doc.id: doc.data()['ownerId'] == space.uid,
    };
  }

  /// Removes only membership, or deletes the workspace access record.
  @override
  Future<void> remove(String team, bool delete) async {
    final ref = _db.collection('workspaces').doc(team);
    if (delete) {
      await ref.delete();
    } else {
      await ref.update({
        'members': FieldValue.arrayRemove([space.uid!]),
      });
    }
    if (active.value == this && space.workspace == team) select(null);
  }

  /// Copies each device task once even after a partial retry.
  @override
  Future<int> importGuest() async {
    var imported = 0;
    for (final row in (await GuestStore.instance.readTasks()).entries) {
      if (row.value['trashed'] == true) continue;
      final receipt = _db.doc(space.receipt(row.key));
      final target = collection('tasks').doc();
      final added = await _db.runTransaction<bool>((tx) async {
        if ((await tx.get(receipt)).exists) return false;
        tx.set(target, <String, dynamic>{
          ...row.value,
          ...space.fields,
        });
        tx.set(receipt, {'target': target.id});
        return true;
      });
      if (added) imported++;
    }
    return imported;
  }

  /// Atomically moves the latest personal record to a new team identity.
  @override
  Future<void> move(String id, String team) async {
    if (space.workspace != null) throw StateError('Personal tasks only');
    final source = collection('tasks').doc(id);
    final target = _db
        .collection('workspaces')
        .doc(team)
        .collection('tasks')
        .doc();
    await _db.runTransaction((tx) async {
      final data = (await tx.get(source)).data()!;
      if (!space.accepts(data) || data['trashed'] == true) {
        throw StateError('Unavailable');
      }
      tx.set(target, {...data, ...TaskSpace(space.uid, team).fields});
      tx.delete(source);
    });
  }
}

/// Binds Firebase and device storage to the domain session contract.
class FirebaseAccountSessionService implements AccountSessionService {
  @override
  AccountSessionView? get current => AccountSession.active.value;

  @override
  Future<void> open() => DeviceStore.open();

  @override
  void start() => AccountSession.start();

  @override
  void select(String? team) => AccountSession.select(team);
}
