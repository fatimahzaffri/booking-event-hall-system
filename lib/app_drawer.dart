import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'user_provider.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Access the UserProvider to check the role
    final userProv = Provider.of<UserProvider>(context);
    final isAdmin = userProv.isAdmin;

    return Drawer(
      child: Column(
        children: [
          // User Header
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFF2D2D2D)),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.person, size: 40, color: Colors.black),
            ),
            accountName: Text(userProv.userName.isEmpty ? "User Name" : userProv.userName),
            accountEmail: Text(isAdmin ? "admin@event.com" : "user@email.com"),
          ),

          // Common Options (Visible to everyone)
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text("Hall Selection"),
            onTap: () => context.go('/user-home'),
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text("My Bookings"),
            onTap: () => context.go('/history'),
          ),

          const Divider(),

          // --- 2. CONDITIONAL ADMIN SECTION ---
          // This header and the following buttons only show if isAdmin is true
          if (isAdmin) ...[
            const Padding(
              padding: EdgeInsets.only(left: 16.0, top: 10, bottom: 5),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Administrator",
                  style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text("Admin Dashboard"),
              onTap: () => context.go('/admin'),
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Manage Halls"),
              onTap: () => context.go('/manage-halls'),
            ),
            const Divider(),
          ],

          const Spacer(), // Pushes Log Out to the bottom

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Log Out", style: TextStyle(color: Colors.red)),
            onTap: () {
              userProv.logout();
              context.go('/');
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}