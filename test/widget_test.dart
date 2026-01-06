import 'package:flutter/material.dart';

// 1. The main function is required to start the app
void main() {
  runApp(const MyApp());
}

// 2. You need a MaterialApp at the root of your widget tree
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Event Hall Admin',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true, // Modern Android UI style
      ),
      home: const AdminDashboard(),
    );
  }
}

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Overview"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _statCard("Manage Halls", "2 Active"),
            _statCard("Manage Users", "4 Registered"),
            _statCard("Total Bookings", "12 Records"),
            const Spacer(),
            SizedBox(
              width: double.infinity, // Makes the button full width
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  // Logic to add a new hall goes here
                },
                child: const Text("Add New Hall"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper method to create stat cards
  Widget _statCard(String title, String count) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(title),
        trailing: Text(
            count,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
        ),
      ),
    );
  }
}