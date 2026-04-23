import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zenverse/features/authentication/data/auth_repository.dart';
import 'package:zenverse/routes/routes.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'auth_controller.g.dart';

@riverpod
class AuthController extends _$AuthController{

  @override
  Future<void> build() async{

  }

   Future<void> signInWithEmailAndPassword({required String email, required String password}) async {
    
    if(email.trim().isEmpty || password.trim().isEmpty){
      state = AsyncError('Please fill in all fields', StackTrace.current);
      return;
    } 
    
    // Basic email format validation
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      state = AsyncError('Please enter a valid email address', StackTrace.current);
      return;
    }
    
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => ref
      .read(authRepositoryProvider)
      .signInWithEmailAndPassword(email: email, password: password));
    
    if (result.hasValue && result.value != null) {
      // Success - user is signed in
      state = result;
    } else {
      state = result;
    }
   }

   Future<void> createUserWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
    required String phoneNumber
   }) async {
    
    if(email.trim().isEmpty || password.trim().isEmpty || name.trim().isEmpty || phoneNumber.trim().isEmpty){
      state = AsyncError('Please fill in all fields', StackTrace.current);
      return;
    } 
    
    // Basic email format validation
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      state = AsyncError('Please enter a valid email address', StackTrace.current);
      return;
    }
    
    // Password strength validation
    if (password.length < 6) {
      state = AsyncError('Password must be at least 6 characters long', StackTrace.current);
      return;
    }
    
    // Phone number basic validation
    if (phoneNumber.length < 10) {
      state = AsyncError('Please enter a valid phone number', StackTrace.current);
      return;
    }
    
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => ref
      .read(authRepositoryProvider)
      .registerWithEmailAndPassword(
        email: email, 
        password: password, 
        name: name, 
        phoneNumber: phoneNumber));
    
    if (result.hasValue) {
      // Registration successful (user is signed out and needs to verify email)
      state = result;
    } else {
      state = result;
    }
   }

   Future<void> sendPasswordResetEmail({required String email}) async {
    if(email.trim().isEmpty){
      state = AsyncError('Please enter your email address', StackTrace.current);
      return;
    } 
    
    // Basic email format validation
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      state = AsyncError('Please enter a valid email address', StackTrace.current);
      return;
    }
    
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => ref
      .read(authRepositoryProvider)
      .sendPasswordResetEmail(email: email));
    
    if (result.hasValue) {
      // Success - password reset email sent
      state = result;
    } else {
      state = result;
    }
   }

   Future<void> resendVerificationEmail({String? email}) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => ref
      .read(authRepositoryProvider)
      .resendVerificationEmail(email: email));
    
    if (result.hasValue) {
      // Success - verification email resent
      state = result;
    } else {
      state = result;
    }
   }

   Future<void> checkEmailVerification() async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => ref
      .read(authRepositoryProvider)
      .checkEmailVerification());
    
    if (result.hasValue) {
      // If email is verified, update the user document in Firestore
      final isVerified = result.value as bool;
      if (isVerified) {
        await _updateUserVerificationStatus();
      }
      state = result;
    } else {
      state = result;
    }
   }

   Future<void> signInAfterVerification({required String email, required String password}) async {
    if(email.trim().isEmpty || password.trim().isEmpty){
      state = AsyncError('Please fill in all fields', StackTrace.current);
      return;
    } 
    
    // Basic email format validation
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      state = AsyncError('Please enter a valid email address', StackTrace.current);
      return;
    }
    
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() => ref
      .read(authRepositoryProvider)
      .signInWithEmailAndPassword(email: email, password: password));
    
    if (result.hasValue && result.value != null) {
      // Success - user is signed in
      state = result;
    } else {
      state = result;
    }
   }

   Future<void> _updateUserVerificationStatus() async {
    try {
      final user = ref.read(authRepositoryProvider).currentUser;
      if (user != null) {
        final firestore = FirebaseFirestore.instance;
        await firestore
          .collection('users')
          .doc(user.uid)
          .update({'emailVerified': true});
      }
    } catch (e) {
      // Silently handle this error as it's not critical
      print('Failed to update user verification status: $e');
    }
   }

   Future<void> signOut() async {
    state = const AsyncLoading();
    try {
      await ref.read(authRepositoryProvider).signOut();
      state = const AsyncData(null);
    } catch (e) {
      state = AsyncError('Failed to sign out: $e', StackTrace.current);
    }
   }

}