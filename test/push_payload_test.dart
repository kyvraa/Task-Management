import 'package:flutter_test/flutter_test.dart';
import 'package:task_management/data/datasources/remote/push_payload.dart';
/// Tests push payload behavior.
void main() {
  test('rejects invalid IDs', () {
    expect(PushPayload.parse({}), isNull);
    expect(PushPayload.parse({'taskId': 1}), isNull);
    expect(PushPayload.parse({'taskId': ' '}), isNull);
  });
  test('encodes route segments', () {
    expect(PushPayload.parse({'taskId': 'a/b ?'})!.location, '/task/a%2Fb%20%3F');
  });
}
