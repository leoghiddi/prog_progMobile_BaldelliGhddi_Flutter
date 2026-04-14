import 'package:flutter/material.dart';
import 'package:goodgames/screens/profile_screen.dart';
import 'package:goodgames/ui_compoents/bottom_menu.dart';
import 'package:goodgames/ui_compoents/top_bar.dart' as topbar;

import 'home_screen.dart';
import 'search_screen.dart';


class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> {
  NavItem currentTab = NavItem.home;
  late final List<Widget> screens;

  @override
  void initState() {
    super.initState();
    screens = [
      const HomeScreen(),
      const ProfileScreen(),
      const SearchScreen(),
      
    ];
  }

  void handleTabSelected(NavItem tab) {
    setState(() {
      currentTab = tab;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const topbar.Topbar(
        title: 'Goodgames',
      ),
      body: screens[getCurrentIndex(currentTab)],
      bottomNavigationBar: CustomBottomNavBar(
        currentTab: currentTab,
        onTabSelected: handleTabSelected,
      ),
    );
  }

  int getCurrentIndex(NavItem item) {
    switch (item) {
      case NavItem.home:
        return 0;
      case NavItem.profile:      
        return 1;
      case NavItem.search:
        return 2;
    }
  }
}