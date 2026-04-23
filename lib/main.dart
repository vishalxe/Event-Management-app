import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zenverse/firebase_options.dart';
import 'package:zenverse/routes/routes.dart';
import 'package:zenverse/util/appstyles.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp( ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context,WidgetRef ref) {
    return MaterialApp.router(
      routerConfig: ref.watch(goRouterProvider),
      debugShowCheckedModeBanner: false,
      title: 'ZenVerse',
      theme: ThemeData(
         brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        primaryColor: const Color(0xFF89FC03), // Green
        colorScheme: ColorScheme.fromSeed(seedColor: Appstyles.mainColor),
        fontFamily: 'Mazaeni',
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          //titleTextStyle: Appstyles.headingTextStyle,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.black),
          bodyMedium: TextStyle(color: Colors.black),
        )),
        //logout button
        
        );
      
      //home: const MyHomePage(title: 'Flutter Demo Home Page'),
      
    
  }
}
