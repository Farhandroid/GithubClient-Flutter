/// A failed call to the GitHub API.
sealed class ApiFailure implements Exception {
  const new();
}

/// The device could not reach the API.
final class NetworkFailure extends ApiFailure {
  const new();
}

/// GitHub returned 404.
final class NotFoundFailure extends ApiFailure {
  const new();
}

/// The public rate limit is used up until [resetAt].
final class RateLimitedFailure extends ApiFailure {
  const new(this.resetAt);

  /// When GitHub will accept requests again, in UTC.
  final DateTime resetAt;
}

/// Any other failure, including a body that is not JSON.
final class UnknownFailure extends ApiFailure {
  const new();
}
