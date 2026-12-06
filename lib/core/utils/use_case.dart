import 'result.dart';

/// Single-responsibility contract: each use case does exactly one thing.
abstract interface class UseCase<T, Params> {
  Future<Result<T>> call(Params params);
}

class NoParams {
  const NoParams();
}
