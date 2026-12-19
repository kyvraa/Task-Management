/// Asynchronous operation with a single result.
abstract class Usecase<Result, Params> {
  /// Executes the operation with the supplied parameters.
  Future<Result> call({Params params});
}

/// Asynchronous operation with a stream of results.
abstract class Usecase2<Result, Params> {
  /// Executes the operation with the supplied parameters.
  Stream<Result> call({Params params});
}
