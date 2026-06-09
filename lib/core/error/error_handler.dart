import 'package:firebase_auth/firebase_auth.dart';

import 'exceptions.dart';
import 'failures.dart';

Failure mapExceptionToFailure(Object error) {
  if (error is AuthException) return AuthFailure(error.message);
  if (error is ServerException) return ServerFailure(error.message);
  if (error is FirebaseAuthException) {
    return AuthFailure(_authMessage(error));
  }
  if (error is FirebaseException) {
    return ServerFailure(error.message ?? 'Firebase request failed.');
  }
  return ServerFailure(error.toString());
}

String _authMessage(FirebaseAuthException error) {
  switch (error.code) {
    case 'invalid-email':
      return 'Enter a valid email address.';
    case 'user-disabled':
      return 'This account has been disabled.';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Invalid email or password.';
    case 'email-already-in-use':
      return 'An account already exists for this email.';
    case 'weak-password':
      return 'Password should be at least 6 characters.';
    default:
      return error.message ?? 'Authentication failed.';
  }
}
