import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../hall_provider.dart';
import 'package:booking_event_hall_systems/admin_drawer.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final halls = Provider.of<HallProvider>(context).halls;

    return Scaffold(
      backgroundColor: Colors.white,
      // --- ADDING THE DRAWER HERE ---
      drawer: const AdminDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        title: const Text("Event Space Manager",
            style: TextStyle(fontFamily: 'Serif', fontWeight: FontWeight.bold)),
        // The menu icon appears automatically because we added a drawer
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Dashboard Overview",
                style: TextStyle(fontSize: 24, fontFamily: 'Serif', fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            const Text("Manage Event Halls",
                style: TextStyle(fontSize: 20, fontFamily: 'Serif')),
            const SizedBox(height: 10),

            // Hall List Cards
            ...halls.map((hall) => _buildAdminHallCard(context, hall)),

            const SizedBox(height: 30),
            const Text("Users Account",
                style: TextStyle(fontSize: 20, fontFamily: 'Serif')),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  border: Border.all(color: Colors.black, width: 1.5),
                  borderRadius: BorderRadius.circular(10)
              ),
              child: FutureBuilder<AggregateQuerySnapshot>(
                future: FirebaseFirestore.instance.collection('users').count().get(),
                builder: (context, snapshot) {
                  // While loading, show "..."
                  String count = "...";
                  if (snapshot.hasData) {
                    count = snapshot.data!.count.toString();
                  }

                  return Text("Total users: $count",
                      style: const TextStyle(fontSize: 18, fontFamily: 'Serif'));
                },
              ),
            ),

            const SizedBox(height: 20),

            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: () => context.push('/admin/hall-manager'),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Text("Event hall manager",
                        style: TextStyle(color: Colors.blue, fontSize: 18, fontFamily: 'Serif')),
                    SizedBox(width: 10),
                    Icon(Icons.arrow_circle_right, color: Colors.grey, size: 45),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  // Optimized Hall Card
  Widget _buildAdminHallCard(BuildContext context, Hall hall) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.black, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(hall.title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Serif')),
          const SizedBox(height: 10),
          Text("Capacity: ${hall.capacity}", style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 20),
          Center(
            child: ElevatedButton(
              onPressed: () => context.push('/admin/edit-hall/${hall.title}'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD8B4F8),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text("View Hall", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}