import 'failure.dart';

/// Lichtgewicht Either-achtig resultaattype: Success of Error.
/// Voorkomt het lekken van excepties naar de presentatielaag.
sealed class Result<T> {
  const Result();

  R when<R>({
    required R Function(T value) success,
    required R Function(Failure failure) failure,
  }) {
    final self = this;
    if (self is Success<T>) return success(self.value);
    return failure((self as ResultFailure<T>).failure);
  }

  bool get isSuccess => this is Success<T>;

  T? get valueOrNull => this is Success<T> ? (this as Success<T>).value : null;

  Failure? get failureOrNull =>
      this is ResultFailure<T> ? (this as ResultFailure<T>).failure : null;
}

class Success<T> extends Result<T> {
  const Success(this.value);
  final T value;
}

class ResultFailure<T> extends Result<T> {
  const ResultFailure(this.failure);
  final Failure failure;
}
