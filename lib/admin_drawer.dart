import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'user_provider.dart';
import 'booking_provider.dart';

class AdminDrawer extends StatelessWidget {
  const AdminDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          // Drawer Header
          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFFD8B4F8)),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.admin_panel_settings, size: 40, color: Colors.black),
            ),
            accountName: const Text("Admin User",
                style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontFamily: 'Serif')),
            accountEmail: const Text("admin@eventflow.com",
                style: TextStyle(color: Colors.black54, fontFamily: 'Serif')),
          ),

          // Navigation Items
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text("Dashboard", style: TextStyle(fontFamily: 'Serif')),
            onTap: () => context.go('/admin'),
          ),
          ListTile(
            leading: const Icon(Icons.business),
            title: const Text("Hall Manager", style: TextStyle(fontFamily: 'Serif')),
            onTap: () => context.push('/admin/hall-manager'),
          ),
          ListTile(
            leading: const Icon(Icons.book_online),
            title: const Text("Manage Bookings", style: TextStyle(fontFamily: 'Serif')),
            onTap: () => context.push('/admin/bookings'),
          ),

          const Spacer(), // Pushes logout to the bottom
          const Divider(),

          // --- LOGOUT BUTTON ---
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text("Logout",
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontFamily: 'Serif')),
            onTap: () {
              // 1. Reset any session data if necessary
              context.read<UserProvider>().logout();
              // 2. Go back to Login or Guest Page
              context.go('/');
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}