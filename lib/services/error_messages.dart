import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../widgets/common_widgets.dart';

// Changes the error codes of Firebase into simple messages.
String getErrorMessage(Object error) {
  if (error is String) return error; // our own message
  if (error is TimeoutException) {
    return 'This is taking too long. Check your internet and try again';
  }
  String code = error is FirebaseException ? error.code : '';
  switch (code) {
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
      return 'Wrong email or password. No account yet? Sign up first';
    case 'email-already-in-use':
      return 'This email already has an account. Go back and log in';
    case 'operation-not-allowed':
      return 'Turn on Email/Password login in Firebase';
    case 'too-many-requests':
      return 'Too many tries. Please wait and try again';
    case 'network-request-failed':
    case 'unavailable':
      return 'No internet connection';
    case 'permission-denied':
      return 'Not allowed. Check the Firestore rules and your role';
    default:
      // The code helps us find the problem
      return 'Something went wrong. Please try again ($code)';
  }
}

// Runs some online work. Shows a message and returns false if it fails.
Future<bool> tryOnline(Future<void> Function() work) async {
  try {
    await work();
    return true;
  } catch (error) {
    showToast(getErrorMessage(error), long: true);
    return false;
  }
}
