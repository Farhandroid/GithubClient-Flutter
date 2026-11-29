/// Riverpod retry policy that leaves the error visible.
Duration? noRetry(int retryCount, Object error) => null;
