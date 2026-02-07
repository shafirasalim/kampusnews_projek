import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/home/view/home_view.dart';
import '../../features/profile/view/profile_view.dart';
import '../../features/auth/view/login_view.dart';
import '../../features/auth/viewmodel/auth_viewmodel.dart';
import '../../features/notification/view/notification_view.dart';

class MainNavigationView extends StatefulWidget {
  const MainNavigationView({super.key});

  @override
  State<MainNavigationView> createState() => _MainNavigationViewState();
}

class _MainNavigationViewState extends State<MainNavigationView> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    HomeView(),
    Center(child: Text('Explore')),
    NotificationView(),
    ProfileView(),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final authVm = context.read<AuthViewModel>();

    if (authVm.redirectTabIndex != null) {
      _currentIndex = authVm.redirectTabIndex!;
      authVm.clearRedirect();
    }
  }

  Future<void> _onTap(int index) async {
    final authVm = context.read<AuthViewModel>();

    // Guard Notification
    if (index == 2 && !authVm.isLoggedIn) {
      authVm.setRedirectTab(2);

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => LoginView(),
        ),
      );

      return;
    }

    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.blue,
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.white70,
        onTap: _onTap,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore),
            label: 'Explore',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Notification',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
