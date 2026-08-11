import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../screens/crop_management_screen.dart';
import '../screens/user_management_screen.dart';
import '../screens/daily_harvest_screen.dart';
import '../screens/order_management_screen.dart';
import '../screens/customer_management_screen.dart';
import '../screens/salary_management_screen.dart';
import '../screens/attendance_screen.dart';
import '../screens/my_paysheets_screen.dart';
import '../screens/activity_log_screen.dart';
import '../screens/profile_screen.dart';

import '../screens/auth/auth_wrapper.dart';
import '../screens/auth/login_screen.dart';

class CustomAppDrawer extends StatelessWidget {
  const CustomAppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userModel = authProvider.userModel;

    if (userModel == null) {
      return const Drawer(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final role = userModel.role;
    final email = userModel.email;

    return Drawer(
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
            ),
            accountName: Text(
              role,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            accountEmail: Text(email),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(
                _getRoleIcon(role),
                size: 40,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                ListTile(
                  leading: const Icon(Icons.home),
                  title: const Text('Home Dashboard'),
                  onTap: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const AuthWrapper()),
                      (route) => false,
                    );
                  },
                ),
                if (role == 'Admin' || role == 'Farm Manager')
                  ListTile(
                    leading: const Icon(Icons.agriculture),
                    title: const Text('Crop Management'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CropManagementScreen(),
                        ),
                      );
                    },
                  ),
                if (role == 'Admin')
                  ListTile(
                    leading: const Icon(Icons.groups),
                    title: const Text('Manage Users'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const UserManagementScreen(),
                        ),
                      );
                    },
                  ),
                if (role == 'Admin')
                  ListTile(
                    leading: const Icon(Icons.security),
                    title: const Text('Activity Logs'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ActivityLogScreen(),
                        ),
                      );
                    },
                  ),
                if (role == 'Admin' || role == 'Farm Manager')
                  ListTile(
                    leading: const Icon(Icons.request_quote),
                    title: const Text('Salary & Paysheets'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SalaryManagementScreen(),
                        ),
                      );
                    },
                  ),
                if (role == 'Worker' || role == 'Farm Manager')
                  ListTile(
                    leading: const Icon(Icons.request_quote_outlined),
                    title: const Text('My Paysheets'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const MyPaysheetsScreen(),
                        ),
                      );
                    },
                  ),
                if (role == 'Worker' || role == 'Admin' || role == 'Farm Manager')
                  ListTile(
                    leading: const Icon(Icons.access_time),
                    title: const Text('Attendance Tracker'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AttendanceScreen(),
                        ),
                      );
                    },
                  ),
                if (role == 'Worker' || role == 'Admin' || role == 'Farm Manager')
                  ListTile(
                    leading: const Icon(Icons.yard),
                    title: const Text('Log Harvest'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DailyHarvestScreen(),
                        ),
                      );
                    },
                  ),
                if (role == 'Sales Officer' || role == 'Admin' || role == 'Farm Manager')
                  ListTile(
                    leading: const Icon(Icons.shopping_cart),
                    title: const Text('Manage Orders'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const OrderManagementScreen(),
                        ),
                      );
                    },
                  ),
                if (role == 'Sales Officer' || role == 'Admin')
                  ListTile(
                    leading: const Icon(Icons.contact_phone),
                    title: const Text('Manage Customers'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CustomerManagementScreen(),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile & Settings'),
            onTap: () {
              Navigator.pop(context); // Close drawer
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
            },
          ),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return SwitchListTile(
                title: const Text('Dark Mode'),
                secondary: Icon(themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode),
                value: themeProvider.isDarkMode,
                activeColor: Theme.of(context).primaryColor,
                onChanged: (value) {
                  themeProvider.toggleTheme(value);
                },
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Log Out', style: TextStyle(color: Colors.red)),
            onTap: () async {
              await FirebaseAuth.instance.signOut();
              await authProvider.logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  IconData _getRoleIcon(String role) {
    switch (role) {
      case 'Admin':
        return Icons.admin_panel_settings;
      case 'Farm Manager':
        return Icons.grass;
      case 'Sales Officer':
        return Icons.storefront;
      case 'Worker':
      default:
        return Icons.handyman;
    }
  }
}
