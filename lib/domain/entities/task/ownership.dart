/// A single list and its access boundary. Null identity means device storage.
class TaskSpace {
  final String? uid;
  final String? workspace;
  const TaskSpace(this.uid, [this.workspace]);

  /// Cloud fields written on creation and inherited by recurring tasks.
  Map<String, dynamic> get fields => {
    'ownerId': workspace == null ? uid : null,
    'workspaceId': workspace,
  };

  /// Rejects ambiguous or foreign cloud records.
  bool accepts(Map<String, dynamic> data) =>
      uid != null &&
      uid!.isNotEmpty &&
      fields.entries.every(
        (e) => data.containsKey(e.key) && data[e.key] == e.value,
      );

  /// A receipt survives moves and deletion. Scope it to the destination user.
  String receipt(String source) {
    if (uid == null ||
        workspace != null ||
        source.isEmpty ||
        source.contains('/')) {
      throw ArgumentError('Personal destination and guest identity required');
    }
    return 'users/$uid/imports/$source';
  }
}
