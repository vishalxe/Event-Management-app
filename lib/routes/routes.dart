import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zenverse/features/authentication/presentation/screens/registration_screen.dart';
import 'package:zenverse/features/authentication/presentation/screens/sign_in_screen.dart';
import 'package:zenverse/features/authentication/presentation/screens/forgot_password_screen.dart';
import 'package:zenverse/features/user_management/presentation/screens/main_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zenverse/routes/go_router_refresh_stream.dart';
import 'package:zenverse/features/user_management/presentation/screens/splash_screen.dart';

part 'routes.g.dart';

enum AppRoutes {
  splash,
  signIn,
  main,
  register,
  forgottenPassword,
  account,
  settings,
  favorites,
  search,
  notifications,
}

final firebaseAuthProvider = Provider((ref) => FirebaseAuth.instance);

@riverpod
GoRouter goRouter(Ref ref) {
  final firebaseAuth = ref.watch(firebaseAuthProvider);
  return GoRouter( 
    initialLocation: '/splash' ,
    debugLogDiagnostics: true,
    redirect: (ctx, state){
      final currentUser = firebaseAuth.currentUser;
      final isLoggedIn = currentUser != null;
      final isEmailVerified = currentUser?.emailVerified ?? false;
      final currentPath = state.uri.toString();
      
      // Debug logging
      print('=== ROUTE REDIRECT CHECK ===');
      print('Current User: ${currentUser?.uid ?? "null"}');
      print('Is Logged In: $isLoggedIn');
      print('Is Email Verified: $isEmailVerified');
      print('Current Path: $currentPath');
      
      // Never redirect away from splash; it will navigate after animation
      if (currentPath == '/splash') {
        return null;
      }
      
      // Special case: if user just registered and is on sign-in, don't redirect
      if(isLoggedIn && !isEmailVerified && currentPath == '/signIn'){
        print('User logged in but email not verified, staying on sign-in');
        return null; // Don't redirect, stay on sign-in
      }
      
      // If user is logged in and email is verified, redirect to main
      if(isLoggedIn && isEmailVerified && (currentPath == '/signIn')){
        print('User logged in and email verified, redirecting to main');
        return '/main';
      }
      
      // If user is not logged in and trying to access main, redirect to sign-in
      if(!isLoggedIn && currentPath.startsWith('/main')){
        print('User not logged in, redirecting to sign-in');
        return '/signIn';
      }
      
      print('No redirect needed');
      return null;
    },
    refreshListenable: GoRouterRefreshStream(firebaseAuth.authStateChanges()),
    routes:[
    GoRoute(path: '/splash', 
    name: AppRoutes.splash.name, 
    builder: (context, state) => const SplashScreen()),
    GoRoute(path: '/signIn', 
    name: AppRoutes.signIn.name, 
    builder: (context, state) => const SignInScreen()),

    GoRoute(path: '/main', 
    name: AppRoutes.main.name,
    builder: (context, state) => const MainScreen()),

    GoRoute(path: '/register', 
    name: AppRoutes.register.name,  
    builder: (context, state) => RegistrationScreen()),

    GoRoute(path: '/forgotPassword', 
    name: AppRoutes.forgottenPassword.name,  
    builder: (context, state) => const ForgotPasswordScreen()),

    // GoRoute(path: '/account', 
    // name: AppRoutes.account.name,
    // builder: (context, state) => const AccountPage()),

    // GoRoute(path: '/settings', 
    // name: AppRoutes.settings.name,
    // builder: (context, state) => const SettingsPage()),

    // GoRoute(path: '/favorites',
    // name: AppRoutes.favorites.name,
    // builder: (context, state) => const FavoritesPage()),

    // GoRoute(path: '/search',
    // name: AppRoutes.search.name,
    // builder: (context, state) => const SearchPage()),

    // GoRoute(path: '/notifications',
    // name: AppRoutes.notifications.name,
    // builder: (context, state) => const NotificationsPage()),
    
  ]);
}