import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'login_screen.dart';
import '../dashboard/admin_dashboard.dart';
import '../dashboard/manager_dashboard.dart';
import '../dashboard/worker_dashboard.dart';
import '../dashboard/sales_dashboard.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final userModel = authProvider.userModel;

        if (userModel == null) {
          return const LoginScreen();
        }

        // Role-based routing
        switch (userModel.role) {
          case 'Admin':
            return const AdminDashboard();
          case 'Farm Manager':
            return const ManagerDashboard();
          case 'Worker':
            return const WorkerDashboard();
          case 'Sales Officer':
            return const SalesDashboard();
          default:
            return const LoginScreen(); // Fallback
        }
      },
    );
  }
}
