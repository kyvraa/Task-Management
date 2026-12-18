import 'package:injectable/injectable.dart';
import 'package:task_management/data/datasources/local/guest_store.dart';
import 'package:task_management/domain/repositories/cache/derived_cache_repository.dart';

/// SQLite-backed derived cache in the guest database cache table.
///
/// Holds only recomputable aggregates (analytics reports). Guest tasks and
/// activity remain the source of truth in their own tables, account data
/// stays in Firestore, and workspace snapshots are never cached here.
@LazySingleton(as: DerivedCacheRepository)
class SqliteDerivedCache implements DerivedCacheRepository {
  @override
  Future<Map<String, dynamic>?> read(String key) async {
    if (!GuestStore.isOpen) return null;
    try {
      return await GuestStore.instance.cacheRead(key);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> write(
    String key,
    Map<String, dynamic> value, {
    required Duration ttl,
  }) async {
    if (!GuestStore.isOpen) return;
    try {
      await GuestStore.instance.cacheWrite(key, value, ttl: ttl);
    } catch (_) {
      // Cache is disposable; a failed write only costs a recompute.
    }
  }

  @override
  Future<void> invalidate(String prefix) async {
    if (!GuestStore.isOpen) return;
    try {
      await GuestStore.instance.invalidateCache(prefix);
    } catch (_) {}
  }
}
