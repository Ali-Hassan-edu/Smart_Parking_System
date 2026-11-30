sealed class Failure {
  const Failure(this.message);

  final String message;
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Network request failed.']);
}

class StorageFailure extends Failure {
  const StorageFailure([super.message = 'Local storage is unavailable.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure([
    super.message = 'The submitted values are invalid.',
  ]);
}

class NotImplementedFailure extends Failure {
  const NotImplementedFailure([
    super.message = 'This operation is not implemented in Phase 1.',
  ]);
}
