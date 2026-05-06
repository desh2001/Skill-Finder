import 'package:flutter/material.dart';
import 'package:skill_finder/screens/categories_screen.dart';
import 'package:skill_finder/screens/near_me_screen.dart';
import 'package:skill_finder/screens/user_bookings_screen.dart';
import 'package:skill_finder/screens/user_profile_screen.dart';
import 'package:skill_finder/components/custom_bottom_nav_bar.dart';
import 'package:skill_finder/screens/admin/admin_bookings_screen.dart';
import 'package:provider/provider.dart';
import 'package:skill_finder/providers/user_provider.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;
    final isAdmin = user?.role == "Admin";

    final List<Widget> screens = [
      const CategoriesScreen(),
      const NearMeScreen(),
      isAdmin ? const AdminBookingsScreen() : const UserBookingsScreen(),
      const UserProfileScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
