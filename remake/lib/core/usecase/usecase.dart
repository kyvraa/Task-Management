/// Asynchronous operation with a single result.
abstract class Usecase<Type, Params> {
  /// Executes the operation with the supplied parameters.
  Future<Type> call({Params params});
}

/// Asynchronous operation with a stream of results.
abstract class Usecase2<Type, Params> {
  /// Executes the operation with the supplied parameters.
  Stream<Type> call({Params params});
}
