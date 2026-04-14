
import 'package:flutter/material.dart';

enum NavItem {
  home,
  profile,
  search,
}

class CustomBottomNavBar extends StatelessWidget {
  final NavItem currentTab;
  final Function(NavItem) onTabSelected;

  const CustomBottomNavBar({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: const Color(0xFFBD1212), 
      unselectedItemColor: Colors.grey,
      selectedFontSize: 12,
      unselectedFontSize: 12,
      currentIndex: getCurrentIndex(currentTab),
      onTap: (index) {
        onTabSelected(getNavItemFromIndex(index));
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home_outlined),
          activeIcon: Icon(Icons.home),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Account',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.search_outlined),
          activeIcon: Icon(Icons.search),
          label: 'Cerca',
        ),
      ],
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

  NavItem getNavItemFromIndex(int index) {
    switch (index) {
      case 0:
        return NavItem.home;
      case 1:
        return NavItem.profile;
      case 2:
        return NavItem.search;
      default:
        return NavItem.home;
    }
  }
}