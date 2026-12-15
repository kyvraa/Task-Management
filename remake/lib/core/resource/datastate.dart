/// Result of a repository operation.
abstract class DataState<T> {
  final T? value;
  final String? err;

  const DataState({this.value, this.err});
}

/// Carries a successful operation's result.
class DataSuccess<T> extends DataState<T> {
  const DataSuccess(T value) : super(value: value);
}

/// Carries the error reported by a failed operation.
class DataFailed<T> extends DataState<T> {
  const DataFailed(String err) : super(err: err);
}
