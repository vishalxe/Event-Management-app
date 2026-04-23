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

class RegistrationScreen extends ConsumerStatefulWidget {
  const RegistrationScreen({super.key});

  //final String type;

  @override
  ConsumerState<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends ConsumerState<RegistrationScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);

    // Listen to auth controller for error handling
    ref.listen<AsyncValue>(authControllerProvider, (_, state) {
      print('Registration screen listener triggered: hasValue=${state.hasValue}, hasError=${state.hasError}');
      
      state.showAlertDialogOnError(context);
      
      // Handle successful registration (only when there's no error and registration was successful)
      if (state.hasValue && !state.hasError) {
        print('Registration successful, preparing to navigate to sign-in');
        // Show success message and then navigate to sign-in
        state.showSuccessDialog(
          context,
          title: 'Account Created!',
          message: 'Welcome to ZenVerse! Your account has been created successfully. A verification email has been sent to your email address. Please verify your email before signing in.',
        );
        
        // Navigate to sign-in screen after successful registration
        Future.delayed(const Duration(milliseconds: 1000), () {
          print('Navigating to sign-in screen');
          ref.read(goRouterProvider).go('/signIn');
        });
      }
    });

    final state = ref.watch(authControllerProvider);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: Appstyles.mainGradient,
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
                    const CommonLogoWithGlow(
                      logoPath: 'assets/logo.png',
                      mainBlue: Appstyles.mainBlue,
                      mainGreen: Appstyles.mainGreen,
                    ),
                    const SizedBox(height: 24),
                    // Title
                    const CommonTitleText(
                      title: 'Register for ZenVerse',
                      color: Appstyles.mainBlue,
                      fontSize: 26,
                    ),
                    const SizedBox(height: 8),
                    const CommonSubtitleText(
                      subtitle: 'Create your account to get started.',
                      color: Colors.blueGrey,
                      fontSize: 16,
                    ),
                    const SizedBox(height: 28),
                    // Name
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: SizeConfig.getProportionateScreenWidth(0),
                      ),
                      child: CommonTextField(
                        hintText: 'Full Name',
                        textInputType: TextInputType.name,
                        controller: _nameController,
                        prefixIcon: const Icon(Icons.person, color: Appstyles.mainBlue),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Email
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: SizeConfig.getProportionateScreenWidth(0),
                      ),
                      child: CommonTextField(
                        hintText: 'Email',
                        textInputType: TextInputType.emailAddress,
                        controller: _emailController,
                        prefixIcon: const Icon(Icons.email, color: Appstyles.mainBlue),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Phone
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: SizeConfig.getProportionateScreenWidth(0),
                      ),
                      child: CommonTextField(
                        hintText: 'Phone Number',
                        textInputType: TextInputType.phone,
                        controller: _phoneController,
                        prefixIcon: const Icon(Icons.phone, color: Appstyles.mainGreen),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Password
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: SizeConfig.getProportionateScreenWidth(0),
                      ),
                      child: CommonTextField(
                        hintText: 'Password',
                        textInputType: TextInputType.visiblePassword,
                        obscureText: true,
                        controller: _passwordController,
                        prefixIcon: const Icon(Icons.lock, color: Appstyles.mainGreen),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Confirm Password
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: SizeConfig.getProportionateScreenWidth(0),
                      ),
                      child: CommonTextField(
                        hintText: 'Confirm Password',
                        textInputType: TextInputType.visiblePassword,
                        obscureText: true,
                        controller: _confirmPasswordController,
                        prefixIcon: const Icon(Icons.lock_outline, color: Appstyles.mainGreen),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Register Button
                    SizedBox(
                      width: double.infinity,
                      child: CommonButton(
                        onTap: () {
                          final email = _emailController.text.trim();
                          final password = _passwordController.text.trim();
                          final confirmPassword = _confirmPasswordController.text.trim();
                          final name = _nameController.text.trim();
                          final phoneNumber = _phoneController.text.trim();

                          // Check if passwords match
                          if (password != confirmPassword) {
                            // Show error dialog for password mismatch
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
                                  'Passwords do not match. Please make sure both password fields are identical.',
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

                          // Call the auth controller
                          ref.read(authControllerProvider.notifier)
                             .createUserWithEmailAndPassword(
                               email: email,
                               password: password,
                               name: name,
                               phoneNumber: phoneNumber,
                             );
                        },
                        title: 'Register',
                        isLoading: state.isLoading,
                        backgroundColor: Appstyles.mainBlue,
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Already have an account? Sign In
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Already have an account?",
                          style: TextStyle(color: Colors.black87),
                        ),
                        CommonTextButton(
                          text: 'Sign In',
                          color: Appstyles.mainGreen,
                          fontWeight: FontWeight.bold,
                          onPressed: () {
                            // TODO: Navigate to sign in page
                            ref.read(goRouterProvider).go('/signIn');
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