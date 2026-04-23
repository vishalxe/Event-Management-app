import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zenverse/util/appstyles.dart';

extension AsyncValueUi on AsyncValue {
  void showAlertDialogOnError(BuildContext context) {
    if (!isLoading && hasError) {
      // Prevent showing multiple dialogs
      if (ModalRoute.of(context)?.isCurrent != true) return;

      final message = _errorMessage(error!);
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.error, color: Colors.red, size: 40),
          title: Text(
            'Error',
            style: Appstyles.titleTextStyle.copyWith(
              color: Appstyles.mainBlue,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          content: Text(
            message,
            style: Appstyles.normalTextStyle.copyWith(
              color: Colors.black87,
              fontSize: 16,
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Appstyles.mainBlue,
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  void showSuccessDialog(BuildContext context, {String title = 'Success', String message = 'Operation completed successfully'}) {
    if (!isLoading && hasValue) {
      // Prevent showing multiple dialogs
      if (ModalRoute.of(context)?.isCurrent != true) return;

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.check_circle, color: Colors.green, size: 40),
          title: Text(
            title,
            style: Appstyles.titleTextStyle.copyWith(
              color: Appstyles.mainGreen,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          content: Text(
            message,
            style: Appstyles.normalTextStyle.copyWith(
              color: Colors.black87,
              fontSize: 16,
            ),
          ),
          actions: [
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: Appstyles.mainGreen,
                textStyle: const TextStyle(fontWeight: FontWeight.bold),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }
}

String _errorMessage(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'user-not-found':
        return 'No user found with this email address. Please check your email or create a new account.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password is too weak. Please choose a stronger password (at least 6 characters).';
      case 'email-already-in-use':
        return 'An account with this email already exists. Please sign in instead.';
      case 'email-not-verified':
        return 'Please verify your email before signing in. Check your inbox for the verification email.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection and try again.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'operation-not-allowed':
        return 'This operation is not allowed. Please contact support.';
      default:
        return error.message ?? 'Authentication failed. Please try again.';
    }
  } else if (error is String) {
    // Handle custom error messages from validation
    return error;
  } else if (error is Exception) {
    return error.toString();
  }
  return 'An unexpected error occurred. Please try again.';
}