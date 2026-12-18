/// Cache for derived, recomputable values only.
///
/// Implementations must never store credentials, tokens or source-of-truth
/// records here. Entries expire after their TTL and may be invalidated at
/// any time; a miss always falls back to recomputing from the real data.
abstract class DerivedCacheRepository {
  /// Reads a cached value, or null when absent or expired.
  Future<Map<String, dynamic>?> read(String key);

  /// Stores [value] under [key] until [ttl] elapses.
  Future<void> write(
    String key,
    Map<String, dynamic> value, {
    required Duration ttl,
  });

  /// Drops every entry whose key starts with [prefix].
  Future<void> invalidate(String prefix);
}
