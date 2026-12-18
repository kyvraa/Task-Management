/// Identifies the task targeted by a push notification.
class PushPayload {
  final String taskId;
  const PushPayload(this.taskId);
  /// Returns a payload only for a valid task identifier.
  static PushPayload? parse(Map<String, dynamic> data) {
    final id = data['taskId'];
    if (id is! String || id.trim().isEmpty || id.length > 512) return null;
    return PushPayload(id);
  }
  /// Encodes the task identifier as a route.
  String get location => '/task/${Uri.encodeComponent(taskId)}';
}
