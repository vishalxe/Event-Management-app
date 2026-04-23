import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zenverse/util/appstyles.dart';
import 'package:zenverse/features/user_management/presentation/screens/home_screen.dart';
import 'package:zenverse/features/user_management/presentation/screens/notifications_screen.dart';
import 'package:zenverse/features/user_management/presentation/screens/post_event_screen.dart';
import 'package:zenverse/features/user_management/presentation/screens/saved_events_screen.dart';
import 'package:zenverse/features/user_management/presentation/screens/profile_screen.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    if (index == 2) { // Index 2 is the placeholder for the FAB
      _navigateToPostEvent();
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  void _navigateToPostEvent() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const PostEventScreen(),
        fullscreenDialog: true,
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    return InkWell(
      onTap: () => _onItemTapped(index),
      child: Container(
        height: 60,
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: _selectedIndex == index ? Appstyles.mainBlue : Colors.grey,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: _selectedIndex == index ? Appstyles.mainBlue : Colors.grey,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBody: true,
      floatingActionButtonAnimator: const _NoOpFabAnimator(),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          const HomeScreen(),
          const NotificationsScreen(),
          Container(), // Placeholder for the + button
          const SavedEventsScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8.0,
        height: 80,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavItem(0, Icons.home, 'Home'),
            _buildNavItem(1, Icons.notifications, 'Notifications'),
            const SizedBox(width: 48), // Space for the FAB
            _buildNavItem(3, Icons.bookmark, 'Saved Events'),
            _buildNavItem(4, Icons.person, 'Profile'),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        onPressed: _navigateToPostEvent,
        shape: const CircleBorder(),
        backgroundColor: Colors.transparent,
        elevation: 8,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Appstyles.mainBlue, Appstyles.mainGreen],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Icon(Icons.add, color: Colors.white, size: 30),
          ),
        ),
      ),
    );
  }
}

// Keeps the FAB static (no lift on SnackBars/other insets)
class _NoOpFabAnimator extends FloatingActionButtonAnimator {
  const _NoOpFabAnimator();

  @override
  Offset getOffset({
    required Offset begin,
    required Offset end,
    required double progress,
  }) {
    return begin; // Never move from original position
  }

  @override
  Animation<double> getRotationAnimation({required Animation<double> parent}) {
    return const AlwaysStoppedAnimation<double>(0.0);
  }

  @override
  Animation<double> getScaleAnimation({required Animation<double> parent}) {
    return const AlwaysStoppedAnimation<double>(1.0);
  }
}