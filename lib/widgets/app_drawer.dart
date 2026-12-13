import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../app_colors.dart';
import '../screens/deadlines_screen.dart';
import '../screens/holidays_screen.dart';
import '../services/settings_service.dart';
import '../screens/today_screen.dart';

/// Side menu for the main sections. The first three items switch the bottom
/// navigation tab; the rest push a new screen (so back returns here).
class AppDrawer extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelectTab;

  const AppDrawer({
    super.key,
    required this.selectedIndex,
    required this.onSelectTab,
  });

  Widget _tab(BuildContext context, int index, IconData icon, String title) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      selected: selectedIndex == index,
      onTap: () {
        Navigator.pop(context); // close the drawer
        onSelectTab(index);
      },
    );
  }

  Widget _push(BuildContext context, IconData icon, String title, Widget page) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      onTap: () {
        Navigator.pop(context); // close the drawer
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: AppColors.primary),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Image.asset('assets/images/logo.png', height: 56),
                const SizedBox(height: 8),
                const Text(
                  'Bunk Meter',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  user?.displayName ?? user?.email ?? 'Student',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          _tab(context, 0, Icons.dashboard, 'Dashboard'),
          _tab(context, 1, Icons.menu_book, 'My Courses'),
          _tab(context, 2, Icons.calendar_month, 'Semester Plan'),
          const Divider(),
          _push(context, Icons.fact_check, "Today's Classes",
              const TodayScreen()),
          _push(context, Icons.alarm, 'Deadlines', const DeadlinesScreen()),
          _push(context, Icons.celebration, 'Holidays', const HolidaysScreen()),
          const Divider(),
          // Saved with SharedPreferences and restored on startup.
          ValueListenableBuilder<bool>(
            valueListenable: SettingsService.darkMode,
            builder: (context, dark, _) => SwitchListTile(
              secondary: Icon(Icons.dark_mode,
                  color: Theme.of(context).colorScheme.primary),
              title: const Text('Dark mode'),
              value: dark,
              onChanged: SettingsService.setDarkMode,
            ),
          ),
        ],
      ),
    );
  }
}
