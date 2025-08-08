import 'package:flutter/material.dart';
import 'package:trackmyhabit2/files/profile.dart';
import 'package:trackmyhabit2/files/stats.dart';
import 'package:trackmyhabit2/files/today.dart';

import 'categories.dart';
import 'habits.dart';


class Home1Screen extends StatefulWidget {
  const Home1Screen({super.key});

  @override
  State<Home1Screen> createState() => _Home1ScreenState();
}

class _Home1ScreenState extends State<Home1Screen> {
  int _currentIndex = 0;  // Index to track selected BottomNavigationBar item

  // List of pages/screens for each tab
  final List<Widget> _screens = [
    TodayPage(),
    HabitPage(),
    StatsScreen(),
    CategoriesPage(),
    ProfilePage()
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],  // Displays the corresponding screen based on selected tab
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,  // Currently selected tab index
        type: BottomNavigationBarType.fixed,  // Ensures all items are shown
        backgroundColor: Colors.black,  // Dark background color for bottom navigation
        selectedItemColor: Colors.pinkAccent,  // Color for selected tab
        unselectedItemColor: Colors.white70,  // Color for unselected tabs
        onTap: (index) {  // When an item is tapped, update the screen
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.today),
            label: 'Today',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark),
            label: 'Habits',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.check_circle),
            label: 'Stats',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category),
            label: 'Categories',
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
