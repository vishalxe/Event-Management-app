import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zenverse/commom_widgets/async_value_ui.dart';
import 'package:zenverse/commom_widgets/common_logowithglow.dart';
import 'package:zenverse/commom_widgets/common_subtitle.dart';
import 'package:zenverse/commom_widgets/common_textbutton.dart';
import 'package:zenverse/commom_widgets/common_titletext.dart';
import 'package:zenverse/commom_widgets/common_widgets.dart';
import 'package:zenverse/commom_widgets/common_button.dart';
import 'package:zenverse/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:zenverse/routes/routes.dart';
import 'package:zenverse/util/appstyles.dart';
import 'package:zenverse/util/size_config.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showEmailVerificationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.email, color: Colors.orange, size: 40),
        title: Text(
          'Email Not Verified',
          style: Appstyles.titleTextStyle.copyWith(
            color: Appstyles.mainBlue,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        content: const Text(
          'Please check your email and click the verification link before signing in.',
          style: TextStyle(fontSize: 16),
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
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Appstyles.mainGreen,
              textStyle: const TextStyle(fontWeight: FontWeight.bold),
            ),
            onPressed: () {
              Navigator.of(context).pop();
              // Try signing in again (in case user verified email)
              final email = _emailController.text.trim();
              final password = _passwordController.text.trim();
              if (email.isNotEmpty && password.isNotEmpty) {
                ref.read(authControllerProvider.notifier)
                   .signInAfterVerification(email: email, password: password);
              }
            },
            child: const Text('Try Sign In Again'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    ref.listen<AsyncValue>(authControllerProvider, (_,state){
      state.showAlertDialogOnError(context);
      
      // Handle successful sign-in
      if (state.hasValue && state.value != null) {
        // Show success message and then navigate
        state.showSuccessDialog(
          context,
          title: 'Welcome Back!',
          message: 'You have successfully signed in to ZenVerse.',
        );
        
        // Navigate to main screen after successful sign-in
        Future.delayed(const Duration(milliseconds: 1500), () {
          ref.read(goRouterProvider).go('/main');
        });
      }
      
      // Handle email not verified error specifically
      if (state.hasError && state.error is FirebaseAuthException) {
        final error = state.error as FirebaseAuthException;
        if (error.code == 'email-not-verified') {
          _showEmailVerificationDialog(context);
        }
      }
      
      // Handle successful email verification check
      if (state.hasValue && state.value is bool) {
        final isVerified = state.value as bool;
        if (isVerified) {
          state.showSuccessDialog(
            context,
            title: 'Email Verified!',
            message: 'Your email has been verified successfully. You can now sign in to your account.',
          );
        }
      }
    });

    final state= ref.watch(authControllerProvider);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Appstyles.lightBlue, Appstyles.lightGreen],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Card(
              elevation: 16,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(32),
              ),
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 36),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo with a glowing effect
                    CommonLogoWithGlow(
                      logoPath: 'assets/logo.png',
                      mainBlue: Appstyles.mainBlue,
                      mainGreen: Appstyles.mainGreen,
                    ),
                    const SizedBox(height: 24),
                    // Welcome Text
                    CommonTitleText(
                      title: 'Sign In to ZenVerse',
                      color: Appstyles.mainBlue,
                      fontSize: 26,
                    ),
                    const SizedBox(height: 8),
                    CommonSubtitleText(
                      subtitle: 'Welcome back! Please login to your account.',
                      color: Colors.blueGrey[700]!,
                      fontSize: 16,
                    ),
                    const SizedBox(height: 28),
                    // Email TextField
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: SizeConfig.getProportionateScreenWidth(0),
                      ),
                      child: CommonTextField(
                        hintText: 'Enter Email',
                        textInputType: TextInputType.emailAddress,
                        controller: _emailController,
                        prefixIcon: Icon(Icons.email, color: Appstyles.mainBlue),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Password TextField
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: SizeConfig.getProportionateScreenWidth(0),
                      ),
                      child: CommonTextField(
                        hintText: 'Enter Password',
                        textInputType: TextInputType.visiblePassword,
                        obscureText: true,
                        controller: _passwordController,
                        prefixIcon: Icon(Icons.lock, color: Appstyles.mainGreen),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Sign In Button
                    SizedBox(
                      width: double.infinity,
                      child: CommonButton(
                        onTap: () {
                          // TODO: Add sign-in logic
                          final email = _emailController.text.toString().trim();
                          final password = _passwordController.text.toString().trim();
                          ref.read(authControllerProvider.notifier)
                             .signInWithEmailAndPassword(email: email, password: password);
   
                        },
                        title: 'Sign In',
                        isLoading: state.isLoading,
                        backgroundColor: Appstyles.mainBlue,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Forgot Password
                    Align(
                      alignment: Alignment.centerRight,
                      child: CommonTextButton(
                        text: 'Forgot Password?',
                        color: Appstyles.mainBlue,
                        onPressed: () {
                          // Navigate to forgot password screen
                          ref.read(goRouterProvider).go('/forgotPassword');
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Register
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Don't have an account?",
                          style: TextStyle(color: Colors.black87),
                        ),
                        CommonTextButton(
                          text: 'Register',
                          color: Appstyles.mainGreen,
                          fontWeight: FontWeight.bold,
                          onPressed: () {
                            //go to registration screen
                            ref.read(goRouterProvider).go('/register');
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// filepath: c:\Documents\flutter projects\zenverse\lib\commom_widgets\common_widgets.dart
// Add these reusable widgets to your common_widgets.dart file:

