import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zenverse/util/appstyles.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _rotation;
  late final Animation<double> _scale;
  late final Animation<double> _bounce;
  late final Animation<double> _titleRise;
  late final Animation<double> _titleOpacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));

    _rotation = Tween<double>(begin: 0, end: 2 * 3.1415926535)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0.7, end: 1.1).chain(CurveTween(curve: Curves.easeOut)), weight: 50),
      TweenSequenceItem(tween: Tween<double>(begin: 1.1, end: 0.95).chain(CurveTween(curve: Curves.easeInOut)), weight: 25),
      TweenSequenceItem(tween: Tween<double>(begin: 0.95, end: 1.0).chain(CurveTween(curve: Curves.easeOutBack)), weight: 25),
    ]).animate(_controller);

    _bounce = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: -30, end: 10).chain(CurveTween(curve: Curves.easeOut)), weight: 40),
      TweenSequenceItem(tween: Tween<double>(begin: 10, end: -8).chain(CurveTween(curve: Curves.easeInOut)), weight: 30),
      TweenSequenceItem(tween: Tween<double>(begin: -8, end: 0).chain(CurveTween(curve: Curves.easeOut)), weight: 30),
    ]).animate(_controller);

    // Title enters from below with slight delay so it jumps up after logo settles
    _titleRise = Tween<double>(begin: 60, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.35, 1.0, curve: Curves.easeOutBack),
      ),
    );
    _titleOpacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.35, 0.85, curve: Curves.easeOut),
      ),
    );

    _controller.forward();

    // Navigate when animation completes or after a timeout
    unawaited(_navigateAfter());
  }

  Future<void> _navigateAfter() async {
    try {
      await _controller.forward().orCancel;
    } catch (_) {}

    // Small hold to mask routing work
    await Future<void>.delayed(const Duration(milliseconds: 200));

    final User? user = FirebaseAuth.instance.currentUser;
    final bool isLoggedIn = user != null;
    final bool isVerified = user?.emailVerified ?? false;

    if (!mounted) return;
    if (isLoggedIn && isVerified) {
      context.go('/main');
    } else {
      context.go('/signIn');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.translate(
                  offset: Offset(0, _bounce.value),
                  child: Transform.rotate(
                    angle: _rotation.value,
                    child: Transform.scale(
                      scale: _scale.value,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Appstyles.mainBlue.withOpacity(0.1),
                              blurRadius: 20,
                              spreadRadius: 4,
                            )
                          ],
                        ),
                        child: Image.asset(
                          'assets/logo.png',
                          width: 140,
                          height: 140,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Opacity(
                  opacity: _titleOpacity.value,
                  child: Transform.translate(
                    offset: Offset(0, _titleRise.value),
                    child: Text(
                      'ZenVerse',
                      style: Appstyles.headingTextStyle.copyWith(
                        color: Appstyles.mainBlue,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}


