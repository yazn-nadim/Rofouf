import 'package:final_project/core/app_colors.dart';
import 'package:final_project/screens/favorite.dart';
import 'package:final_project/screens/home_page.dart';
import 'package:final_project/screens/profile.dart';
import 'package:flutter/material.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  static const List<Widget> _screens = [HomePage(), Favorite(), Profile()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) =>
              setState(() => _currentIndex = index),
          backgroundColor: Colors.white,
          indicatorColor: AppColors.navy.withValues(alpha: 0.1),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: AppColors.textMuted),
              selectedIcon: Icon(Icons.home_rounded, color: AppColors.navy),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.favorite_border_rounded,
                color: AppColors.textMuted,
              ),
              selectedIcon: Icon(Icons.favorite_rounded, color: AppColors.rust),
              label: 'المفضلة',
            ),
            NavigationDestination(
              icon: Icon(
                Icons.person_outline_rounded,
                color: AppColors.textMuted,
              ),
              selectedIcon: Icon(Icons.person_rounded, color: AppColors.navy),
              label: 'حسابي',
            ),
          ],
        ),
      ),
    );
  }
}