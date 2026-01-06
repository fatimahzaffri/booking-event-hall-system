import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import '../services/database_service.dart';

class AdminBookingManager extends StatelessWidget {
  const AdminBookingManager({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          "Event Space Manager",
          style: TextStyle(color: Colors.black, fontSize: 24, fontFamily: 'Serif'),
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(2),
          child: Divider(color: Colors.black, thickness: 2),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Manage All Bookings",
              style: TextStyle(fontSize: 24, fontFamily: 'Serif', fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 20),

            Expanded(
              // 1. Using StreamBuilder to get ALL bookings from Firestore
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('bookings').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) return const Center(child: Text("Error loading bookings"));
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;

                  if (docs.isEmpty) {
                    return const Center(child: Text("No bookings found in database."));
                  }

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      // 2. Pass the document data and the ID to the card
                      final data = docs[index].data() as Map<String, dynamic>;
                      final docId = docs[index].id;
                      return _buildBookingCard(context, data, docId);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingCard(BuildContext context, Map<String, dynamic> booking, String docId) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "User: ${booking['userId'] ?? 'Unknown'}",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Serif'),
              ),
              // Status Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  booking['status'] ?? "Confirmed",
                  style: TextStyle(color: Colors.green[700], fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text("Hall : ${booking['hallName']}", style: const TextStyle(fontSize: 16, fontFamily: 'Serif')),
          Text("Date : ${booking['bookingDate']}", style: const TextStyle(fontSize: 16, fontFamily: 'Serif')),

          const SizedBox(height: 15),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _adminButton("View Details", () => _showBookingDetails(context, booking)),
              _adminButton("Cancel", () async {
                // 3. Call the delete method from DatabaseService
                await DatabaseService().deleteBooking(docId);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Booking deleted successfully")),
                  );
                }
              }),
            ],
          ),
        ],
      ),
    );
  }

  void _showBookingDetails(BuildContext context, Map<String, dynamic> booking) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Booking Details"),
        content: Text(
            "User: ${booking['userId']}\n"
                "Hall: ${booking['hallName']}\n"
                "Date: ${booking['bookingDate']}\n"
                "Total: RM ${booking['totalPrice']}"
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Close")),
        ],
      ),
    );
  }

  Widget _adminButton(String label, VoidCallback onPressed) {
    return SizedBox(
      width: 130,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE1BEE7),
          foregroundColor: Colors.black,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: Colors.black, width: 0.5),
          ),
        ),
        child: Text(label, style: const TextStyle(fontFamily: 'Serif', fontWeight: FontWeight.bold, fontSize: 13)),
      ),
    );
  }
}