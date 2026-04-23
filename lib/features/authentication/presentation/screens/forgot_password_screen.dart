import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zenverse/commom_widgets/async_value_ui.dart';
import 'package:zenverse/commom_widgets/common_button.dart';
import 'package:zenverse/commom_widgets/common_logowithglow.dart';
import 'package:zenverse/commom_widgets/common_subtitle.dart';
import 'package:zenverse/commom_widgets/common_textbutton.dart';
import 'package:zenverse/commom_widgets/common_titletext.dart';
import 'package:zenverse/commom_widgets/common_widgets.dart';
import 'package:zenverse/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:zenverse/routes/routes.dart';
import 'package:zenverse/util/appstyles.dart';
import 'package:zenverse/util/size_config.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    // Listen to auth controller for error handling
    ref.listen<AsyncValue>(authControllerProvider, (_, state) {
      state.showAlertDialogOnError(context);
      
      // Handle successful password reset email
      if (state.hasValue) {
        // Show success message
        state.showSuccessDialog(
          context,
          title: 'Email Sent!',
          message: 'Password reset instructions have been sent to your email address. Please check your inbox and follow the instructions to reset your password.',
        );
        
        // Navigate back to sign-in after a delay
        Future.delayed(const Duration(milliseconds: 2000), () {
          ref.read(goRouterProvider).go('/signIn');
        });
      }
    });

    final state = ref.watch(authControllerProvider);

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
                    // Title
                    CommonTitleText(
                      title: 'Forgot Password',
                      color: Appstyles.mainBlue,
                      fontSize: 26,
                    ),
                    const SizedBox(height: 8),
                    CommonSubtitleText(
                      subtitle: 'Enter your email address and we\'ll send you instructions to reset your password.',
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
                    const SizedBox(height: 24),
                    // Send Reset Email Button
                    SizedBox(
                      width: double.infinity,
                      child: CommonButton(
                        onTap: () {
                          final email = _emailController.text.trim();
                          if (email.isEmpty) {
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
                                content: const Text(
                                  'Please enter your email address.',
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
                                ],
                              ),
                            );
                            return;
                          }
                          
                          // Call the auth controller to send password reset email
                          ref.read(authControllerProvider.notifier)
                             .sendPasswordResetEmail(email: email);
                        },
                        title: 'Send Reset Email',
                        isLoading: state.isLoading,
                        backgroundColor: Appstyles.mainBlue,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Back to Sign In
                    Align(
                      alignment: Alignment.center,
                      child: CommonTextButton(
                        text: 'Back to Sign In',
                        color: Appstyles.mainBlue,
                        onPressed: () {
                          ref.read(goRouterProvider).go('/signIn');
                        },
                      ),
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
