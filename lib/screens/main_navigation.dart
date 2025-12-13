import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pedo_metreapp/services/stats_service.dart';
import 'package:pedo_metreapp/screens/home_screen.dart';
import 'package:pedo_metreapp/screens/stats_screen.dart';
import 'package:pedo_metreapp/screens/ble_pedometer_screen.dart';
import 'package:pedo_metreapp/screens/settings_screen.dart';

class MainNavigation extends StatefulWidget {
  final String userName;

  const MainNavigation({
    super.key,
    required this.userName,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    // Load user profile and steps from DB (if signed-in)
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await StatsService().loadProfileFromDb();
        await StatsService().loadStepHistoryFromDb();
        setState(() {});
      } catch (e) {
        // ignore errors for now
      }
    });
    _screens = [
      HomeScreen(widget.userName),
      StatsScreen(),
      const BLEPedometerScreen(),
      const SettingsScreen(),
    ];
  }

  void _onNavItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onNavItemTapped,
        backgroundColor: const Color(0xFF1E1E1E),
        selectedItemColor: const Color.fromARGB(255, 126, 86, 249),
        unselectedItemColor: Colors.grey[600],
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_outlined),
            activeIcon: const Icon(Icons.home_filled),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.bar_chart_outlined),
            activeIcon: const Icon(Icons.bar_chart),
            label: 'Stats',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.bluetooth_outlined),
            activeIcon: const Icon(Icons.on_device_training),
            label: 'Device',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings_outlined),
            activeIcon: const Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
