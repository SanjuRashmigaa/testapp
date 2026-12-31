import 'package:firebase_auth/firebase_auth.dart';

enum AppErrorKind {
  auth,
  permissionDenied,
  network,
  validation,
  storage,
  unknown,
}

class AppError implements Exception {
  const AppError({
    required this.kind,
    required this.message,
    this.code,
  });

  final AppErrorKind kind;
  final String message;
  final String? code;

  @override
  String toString() => message;
}

abstract final class AppErrorHandler {
  /// Maps technical exceptions into safe, user-friendly messages without
  /// exposing stack traces, internal keys, or account existence details.
  static AppError fromException(Object error) {
    if (error is AppError) return error;

    if (error is FirebaseAuthException) {
      return _fromFirebaseAuth(error);
    }

    if (error is FirebaseException) {
      return _fromFirebase(error);
    }

    if (error is FormatException) {
      return const AppError(
        kind: AppErrorKind.validation,
        message: 'Some saved data could not be read. Please try again.',
        code: 'format-error',
      );
    }

    return const AppError(
      kind: AppErrorKind.unknown,
      message: 'Something went wrong. Please try again.',
      code: 'unexpected-error',
    );
  }

  static AppError _fromFirebaseAuth(FirebaseAuthException error) {
    return switch (error.code) {
      'invalid-email' => const AppError(
          kind: AppErrorKind.validation,
          message: 'Please enter a valid email address.',
          code: 'invalid-email',
        ),
      'email-already-in-use' => const AppError(
          kind: AppErrorKind.auth,
          message:
              'An account with this email already exists. Please sign in instead.',
          code: 'email-already-in-use',
        ),
      'weak-password' => const AppError(
          kind: AppErrorKind.validation,
          message: 'Choose a stronger password with at least 8 characters.',
          code: 'weak-password',
        ),
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' =>
        const AppError(
          kind: AppErrorKind.auth,
          message: 'Invalid email or password.',
          code: 'invalid-credential',
        ),
      'user-disabled' => const AppError(
          kind: AppErrorKind.auth,
          message: 'This account has been disabled. Contact support.',
          code: 'user-disabled',
        ),
      'too-many-requests' => const AppError(
          kind: AppErrorKind.auth,
          message: 'Too many attempts. Please wait a moment and try again.',
          code: 'too-many-requests',
        ),
      'network-request-failed' => const AppError(
          kind: AppErrorKind.network,
          message: 'Network error. Check your connection and try again.',
          code: 'network-request-failed',
        ),
      _ => AppError(
          kind: AppErrorKind.auth,
          message: 'Authentication failed. Please try again.',
          code: error.code,
        ),
    };
  }

  static AppError _fromFirebase(FirebaseException error) {
    return switch (error.code) {
      'permission-denied' => const AppError(
          kind: AppErrorKind.permissionDenied,
          message: 'You do not have permission to perform this action.',
          code: 'permission-denied',
        ),
      'unavailable' || 'deadline-exceeded' => const AppError(
          kind: AppErrorKind.network,
          message: 'Service temporarily unavailable. Check your connection.',
          code: 'unavailable',
        ),
      'not-found' => const AppError(
          kind: AppErrorKind.storage,
          message: 'The requested item could not be found.',
          code: 'not-found',
        ),
      'unauthenticated' => const AppError(
          kind: AppErrorKind.auth,
          message: 'Please sign in again to continue.',
          code: 'unauthenticated',
        ),
      _ => AppError(
          kind: AppErrorKind.storage,
          message: 'Database error occurred. Please try again.',
          code: error.code,
        ),
    };
  }
}
