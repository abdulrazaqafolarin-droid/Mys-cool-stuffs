import 'package:flutter/material.dart';

import 'core/app_controller.dart';
import 'design/app_theme.dart';
import 'features/auth/auth_screen.dart';
import 'features/exams/simulator_hub_screen.dart';
import 'features/home/home_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/social/social_hub_screen.dart';
import 'screens/news_screen.dart';

class MySchoolApp extends StatelessWidget {
  const MySchoolApp({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'MySchool',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: controller.themeMode,
          home: controller.isSignedIn
              ? HomeShell(controller: controller)
              : AuthScreen(
                  controller: controller,
                  onAuthenticated: controller.signIn,
                ),
        );
      },
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final AppController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final pages = [
      HomeScreen(
        controller: controller,
        onOpenExams: () => setState(() => _index = 1),
        onOpenProfile: () => setState(() => _index = 4),
      ),
      SimulatorHubScreen(repository: controller.exams),
      NewsScreen(
        repository: controller.news,
        notifications: controller.notifications,
      ),
      const SocialHubScreen(),
      ProfileScreen(controller: controller),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Exams',
          ),
          NavigationDestination(
            icon: Icon(Icons.newspaper_outlined),
            selectedIcon: Icon(Icons.newspaper),
            label: 'News',
          ),
          NavigationDestination(
            icon: Icon(Icons.forum_outlined),
            selectedIcon: Icon(Icons.forum),
            label: 'Social',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
