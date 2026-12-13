class PushPayload {
  final String taskId;
  const PushPayload(this.taskId);
  static PushPayload? parse(Map<String, dynamic> data) {
    final id = data['taskId'];
    if (id is! String || id.trim().isEmpty || id.length > 512) return null;
    return PushPayload(id);
  }
  String get location => '/task/${Uri.encodeComponent(taskId)}';
}
