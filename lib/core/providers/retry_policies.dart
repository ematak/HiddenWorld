/// Riverpod retry policy for loads that cannot succeed on a second try,
/// such as bundled content: either the file is fine or it is broken.
///
/// Without it, Riverpod 3 silently retries failed providers for up to ~40
/// seconds, showing a spinner instead of the error and its retry button.
Duration? noRetry(int retryCount, Object error) => null;
