import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zenverse/features/authentication/domain/app_user.dart';

part 'auth_repository.g.dart';

class AuthRepository {

  AuthRepository( this._auth);

  final FirebaseAuth _auth;

  Future<User?> signInWithEmailAndPassword({required String email,required String password}) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Check if email is verified
      if (!userCredential.user!.emailVerified) {
        throw FirebaseAuthException(
          code: 'email-not-verified',
          message: 'Please verify your email before signing in. Check your inbox for the verification email.',
        );
      }
      
      return userCredential.user;
    } catch (e) {
      // Re-throw the error so the controller can handle it properly
      rethrow;
    }
  }

  Future<User?> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
     required String phoneNumber
  }) async {
    try {
      print('Starting registration for email: $email');
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      print('User created with UID: ${userCredential.user!.uid}');
      print('Email verified: ${userCredential.user!.emailVerified}');
      
      // Send email verification
      await userCredential.user!.sendEmailVerification();
      print('Verification email sent');
      
      final firebaseFirestore = FirebaseFirestore.instance;

      final appUser = AppUser(
        name: name,
        phoneNumber: phoneNumber,
        email: email,
        userId: userCredential.user!.uid,
        emailVerified: false,
      );  
      await firebaseFirestore
            .collection('users')
            .doc(userCredential.user!.uid)
            .set(appUser.toMap());
      print('User document created in Firestore');

      // Sign out the user so they must verify email before signing in
      await _auth.signOut();
      print('User signed out after registration');
      
      // Return null to indicate registration was successful but user needs to verify email
      return null;
    } catch (e) {
      print('Registration failed: $e');
      // Re-throw the error so the controller can handle it properly
      rethrow;
    }
  } 

  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> resendVerificationEmail({String? email}) async {
    try {
      if (email != null) {
        // If email is provided, we need to sign in first to resend verification
        // This is a limitation of Firebase - only signed-in users can resend verification
        // We'll show an appropriate message to the user
        throw FirebaseAuthException(
          code: 'requires-recent-login',
          message: 'To resend verification email, please try signing in first. If verification fails, you may need to create a new account.',
        );
      } else {
        // If no email provided, use current user
        final user = _auth.currentUser;
        if (user != null && !user.emailVerified) {
          await user.sendEmailVerification();
        } else {
          throw FirebaseAuthException(
            code: 'user-not-found',
            message: 'No unverified user found to resend verification email.',
          );
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> checkEmailVerification() async {
    try {
      await _auth.currentUser?.reload();
      return _auth.currentUser?.emailVerified ?? false;
    } catch (e) {
      return false;
    }
  }

  Stream<AppUser> loadUserInformation (String userId){
    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((docSnapshot)=> AppUser.fromMap(docSnapshot.data()!));  
  }

  User? get currentUser {
    return _auth.currentUser;
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print('Sign out failed: $e');
    }
  }

}

@riverpod
// ignore: deprecated_member_use_from_same_package
AuthRepository authRepository(AuthRepositoryRef ref) {
  return AuthRepository(FirebaseAuth.instance); 
}   

@riverpod
User? currentUser(CurrentUserRef ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  return authRepo.currentUser;
}

@riverpod
Stream<AppUser> loadUserInformation(LoadUserInformationRef ref,String userId) {
  final authRepo = ref.watch(authRepositoryProvider);
  return authRepo.loadUserInformation(userId);
}  