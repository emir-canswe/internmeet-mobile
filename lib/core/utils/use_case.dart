import 'result.dart';

/// Tek sorumluluk ilkesi: her use case yalnızca tek bir iş yapar.
abstract interface class UseCase<T, Params> {
  Future<Result<T>> call(Params params);
}

class NoParams {
  const NoParams();
}
