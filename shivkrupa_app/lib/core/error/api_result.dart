import 'failure.dart';

/// Standard response wrapper so providers handle errors uniformly —
/// FLUTTER_APP_SPEC.md §4/§8.
sealed class ApiResult<T> {
  const ApiResult();

  R when<R>({
    required R Function(T data) success,
    required R Function(Failure failure) failure,
  }) {
    final self = this;
    if (self is ApiSuccess<T>) return success(self.data);
    return failure((self as ApiFailure<T>).failure);
  }
}

class ApiSuccess<T> extends ApiResult<T> {
  final T data;
  const ApiSuccess(this.data);
}

class ApiFailure<T> extends ApiResult<T> {
  final Failure failure;
  const ApiFailure(this.failure);
}
