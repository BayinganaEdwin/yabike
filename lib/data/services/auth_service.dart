import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Service for handling Firebase Authentication
class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  /// Get current user
  User? get currentUser => _auth.currentUser;

  /// Get auth state stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Check if user is authenticated
  bool get isAuthenticated => _auth.currentUser != null;

  /// Check if email is verified
  bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  /// Sign up with email and password
  Future<AuthResult> signUpWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      // Validate email format
      if (!_isValidEmail(email)) {
        return AuthResult(
          success: false,
          errorMessage: 'Please enter a valid email address',
        );
      }

      // Validate password strength
      final passwordValidation = _validatePassword(password);
      if (!passwordValidation.isValid) {
        return AuthResult(
          success: false,
          errorMessage: passwordValidation.errorMessage ?? 'Invalid password',
        );
      }

      // Create user account
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Update display name if provided
      if (displayName != null && displayName.isNotEmpty) {
        await userCredential.user?.updateDisplayName(displayName);
        await userCredential.user?.reload();
      }

      // Send email verification (OTP)
      await userCredential.user?.sendEmailVerification();

      return AuthResult(
        success: true,
        user: userCredential.user,
        message: 'Account created successfully! Please check your email for verification.',
      );
    } on FirebaseAuthException catch (e) {return AuthResult(
        success: false,
        errorMessage: _getErrorMessage(e.code),
      );
    } on PlatformException catch (e) {return AuthResult(
        success: false,
        errorMessage: _handlePlatformException(e),
      );
    } catch (e) {// Check if it's a network error
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('network') || 
          errorString.contains('timeout') ||
          errorString.contains('unreachable') ||
          errorString.contains('socket') ||
          errorString.contains('apiexception: 7')) {
        return AuthResult(
          success: false,
          errorMessage: 'Network error. Please check your internet connection. If using an emulator, ensure it has internet access. You may also need to add SHA-1 and SHA-256 fingerprints to Firebase Console. See FIREBASE_TROUBLESHOOTING.md for details.',
        );
      }
      return AuthResult(
        success: false,
        errorMessage: 'An unexpected error occurred. Please try again. If the problem persists, check FIREBASE_TROUBLESHOOTING.md',
      );
    }
  }

  /// Sign in with email and password
  Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      return AuthResult(
        success: true,
        user: userCredential.user,
      );
    } on FirebaseAuthException catch (e) {return AuthResult(
        success: false,
        errorMessage: _getErrorMessage(e.code),
      );
    } on PlatformException catch (e) {return AuthResult(
        success: false,
        errorMessage: _handlePlatformException(e),
      );
    } catch (e) {// Check if it's a network error
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('network') || 
          errorString.contains('timeout') ||
          errorString.contains('unreachable') ||
          errorString.contains('socket') ||
          errorString.contains('apiexception: 7')) {
        return AuthResult(
          success: false,
          errorMessage: 'Network error. Please check your internet connection. If using an emulator, ensure it has internet access. You may also need to add SHA-1 and SHA-256 fingerprints to Firebase Console. See FIREBASE_TROUBLESHOOTING.md for details.',
        );
      }
      return AuthResult(
        success: false,
        errorMessage: 'An unexpected error occurred. Please try again. If the problem persists, check FIREBASE_TROUBLESHOOTING.md',
      );
    }
  }

  /// Sign in with Google
  Future<AuthResult> signInWithGoogle() async {
    try {
      // Trigger the Google Sign-In flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // User cancelled the sign-in
        return AuthResult(
          success: false,
          errorMessage: 'Sign-in cancelled',
        );
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final userCredential = await _auth.signInWithCredential(credential);

      return AuthResult(
        success: true,
        user: userCredential.user,
      );
    } on FirebaseAuthException catch (e) {return AuthResult(
        success: false,
        errorMessage: _getErrorMessage(e.code),
      );
    } on PlatformException catch (e) {return AuthResult(
        success: false,
        errorMessage: _handlePlatformException(e),
      );
    } catch (e) {// Check if it's a network error
      final errorString = e.toString().toLowerCase();
      if (errorString.contains('network') || 
          errorString.contains('timeout') ||
          errorString.contains('unreachable') ||
          errorString.contains('socket') ||
          errorString.contains('apiexception: 7')) {
        return AuthResult(
          success: false,
          errorMessage: 'Network error. Please check your internet connection. If using an emulator, ensure it has internet access. You may also need to add SHA-1 and SHA-256 fingerprints to Firebase Console. See FIREBASE_TROUBLESHOOTING.md for details.',
        );
      }
      return AuthResult(
        success: false,
        errorMessage: 'An unexpected error occurred. Please try again. If the problem persists, check FIREBASE_TROUBLESHOOTING.md',
      );
    }
  }

  /// Send email verification (OTP)
  Future<AuthResult> sendEmailVerification() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return AuthResult(
          success: false,
          errorMessage: 'No user is currently signed in',
        );
      }

      if (user.emailVerified) {
        return AuthResult(
          success: false,
          errorMessage: 'Email is already verified',
        );
      }

      await user.sendEmailVerification();

      return AuthResult(
        success: true,
        message: 'Verification email sent! Please check your inbox.',
      );
    } catch (e) {
      return AuthResult(
        success: false,
        errorMessage: 'Failed to send verification email. Please try again.',
      );
    }
  }

  /// Check if email is verified
  Future<bool> checkEmailVerification() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      // Reload user to get latest verification status
      await user.reload();
      final updatedUser = _auth.currentUser;

      return updatedUser?.emailVerified ?? false;
    } catch (e) {return false;
    }
  }

  /// Send password reset email
  Future<AuthResult> sendPasswordResetEmail(String email) async {
    try {
      if (!_isValidEmail(email)) {
        return AuthResult(
          success: false,
          errorMessage: 'Please enter a valid email address',
        );
      }

      await _auth.sendPasswordResetEmail(email: email.trim());

      return AuthResult(
        success: true,
        message: 'Password reset email sent! Please check your inbox.',
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult(
        success: false,
        errorMessage: _getErrorMessage(e.code),
      );
    } catch (e) {
      return AuthResult(
        success: false,
        errorMessage: 'Failed to send password reset email. Please try again.',
      );
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      // Sign out from Firebase Auth
      await _auth.signOut();
      
      // Sign out from Google Sign-In
      await _googleSignIn.signOut();
      
    } catch (e) {rethrow; // Re-throw so caller can handle the error
    }
  }

  /// Delete user account
  Future<AuthResult> deleteAccount() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return AuthResult(
          success: false,
          errorMessage: 'No user is currently signed in',
        );
      }

      await user.delete();

      return AuthResult(
        success: true,
        message: 'Account deleted successfully',
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult(
        success: false,
        errorMessage: _getErrorMessage(e.code),
      );
    } catch (e) {
      return AuthResult(
        success: false,
        errorMessage: 'Failed to delete account. Please try again.',
      );
    }
  }

  /// Validate email format
  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  /// Validate password strength
  PasswordValidation _validatePassword(String password) {
    if (password.length < 6) {
      return PasswordValidation(
        isValid: false,
        errorMessage: 'Password must be at least 6 characters long',
      );
    }

    // Optional: Add more password strength requirements
    // if (!password.contains(RegExp(r'[A-Z]'))) {
    //   return PasswordValidation(
    //     isValid: false,
    //     errorMessage: 'Password must contain at least one uppercase letter',
    //   );
    // }

    return PasswordValidation(isValid: true);
  }

  /// Handle PlatformException errors (Google Play Services errors)
  String _handlePlatformException(PlatformException e) {
    final code = e.code.toLowerCase();
    final message = e.message?.toLowerCase() ?? '';
    
    // Check for Google Play Services error code 7 (NETWORK_ERROR)
    if (code == 'network_error' || 
        message.contains('apiexception: 7') ||
        message.contains('network_error')) {
      return 'Network error detected. This usually means:\n\n'
          '1. SHA-1 and SHA-256 fingerprints are missing in Firebase Console\n'
          '2. Google Play Services needs to be updated\n'
          '3. Network connectivity issue\n\n'
          'Please:\n'
          '• Add SHA fingerprints to Firebase Console (see FIREBASE_TROUBLESHOOTING.md)\n'
          '• Update Google Play Services on your device/emulator\n'
          '• Check your internet connection\n'
          '• Rebuild the app after adding fingerprints';
    }
    
    // Check for other common PlatformException errors
    if (code.contains('sign_in') || message.contains('sign_in')) {
      return 'Sign-in error. Please try again.';
    }
    
    return 'Platform error: ${e.message ?? e.code}. Please check FIREBASE_TROUBLESHOOTING.md for solutions.';
  }

  /// Get user-friendly error message from Firebase error code
  String _getErrorMessage(String code) {
    switch (code) {
      case 'weak-password':
        return 'Password is too weak. Please use at least 6 characters.';
      
      case 'email-already-in-use':
        return 'An account with this email already exists. Please sign in instead or use a different email.';
      
      case 'invalid-email':
        return 'Please enter a valid email address.';
      
      case 'user-disabled':
        return 'This account has been disabled. Please contact support for assistance.';
      
      case 'user-not-found':
        return 'No account found with this email address. Please check your email or sign up for a new account.';
      
      case 'wrong-password':
        return 'Incorrect password. Please check your password and try again.';
      
      case 'invalid-credential':
        return 'The email or password is incorrect. Please check your credentials and try again.';
      
      case 'invalid-verification-code':
        return 'The verification code is invalid or has expired. Please request a new code.';
      
      case 'invalid-verification-id':
        return 'Verification session expired. Please try again.';
      
      case 'too-many-requests':
        return 'Too many failed attempts. Please wait a few minutes before trying again.';
      
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled. Please contact support.';
      
      case 'requires-recent-login':
        return 'For security, please sign in again to continue.';
      
      case 'network-request-failed':
      case 'network_error':
        return 'Unable to connect. Please check your internet connection and try again.';
      
      case 'internal-error':
        return 'Something went wrong on our end. Please try again in a moment.';
      
      default:
        // Check if it's a network-related error
        if (code.toLowerCase().contains('network') || 
            code.toLowerCase().contains('timeout') ||
            code.toLowerCase().contains('unreachable')) {
          return 'Connection problem. Please check your internet and try again.';
        }
        
        // Generic fallback - don't show technical error codes to users
        return 'Something went wrong. Please try again.';
    }
  }
}

/// Result class for authentication operations
class AuthResult {
  final bool success;
  final User? user;
  final String? errorMessage;
  final String? message;

  AuthResult({
    required this.success,
    this.user,
    this.errorMessage,
    this.message,
  });
}

/// Password validation result
class PasswordValidation {
  final bool isValid;
  final String? errorMessage;

  PasswordValidation({
    required this.isValid,
    this.errorMessage,
  });
}

