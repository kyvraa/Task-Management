import 'package:task_management/domain/entities/task/ownership.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const personal = TaskSpace('alice');
  const other = TaskSpace('bob');
  const team = TaskSpace('alice', 'design');
  test('personal and workspace records never overlap', () {
    expect(personal.accepts(personal.fields), isTrue);
    expect(other.accepts(personal.fields), isFalse);
    expect(team.accepts(personal.fields), isFalse);
    expect(personal.accepts(team.fields), isFalse);
    expect(team.accepts(team.fields), isTrue);
    expect(team.accepts({...team.fields, 'ownerId': 'alice'}), isFalse);
    expect(personal.accepts({}), isFalse);
    expect(const TaskSpace(null).accepts(personal.fields), isFalse);
  });
  test('retries share one receipt per account and device task', () {
    final receipts = <String>{};
    expect(receipts.add(personal.receipt('first')), isTrue);
    expect(receipts.add(personal.receipt('first')), isFalse);
    expect(receipts.add(other.receipt('first')), isTrue);
    expect(receipts.add(personal.receipt('second')), isTrue);
    expect(() => team.receipt('first'), throwsArgumentError);
  });
}
