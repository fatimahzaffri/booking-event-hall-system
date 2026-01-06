import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart'; // Added
import '../hall_provider.dart'; // Added

class GuestPage extends StatelessWidget {
  const GuestPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Calling the HallProvider to get real-time data from Firestore
    final hallProv = context.watch<HallProvider>();
    final halls = hallProv.halls;

    return Scaffold(
      backgroundColor: Colors.white70,
      appBar: AppBar(
        leading: const Icon(Icons.menu, color: Colors.black),
        title: const Text("Event Space Manager",
            style: TextStyle(fontFamily: 'Serif', fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () => context.push('/login'),
            child: const Text("Log In", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ElevatedButton(
              onPressed: () => context.push('/register'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text("Sign Up"),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
              decoration: const BoxDecoration(
                color: Colors.lightGreen,
                borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Welcome to Event Space Manager",
                      style: TextStyle(fontSize: 32, fontFamily: 'Serif', fontWeight: FontWeight.bold, height: 1.2)),
                  SizedBox(height: 10),
                  Text("Discover and book the perfect venue for your next unforgettable moment.",
                      style: TextStyle(fontSize: 16, color: Colors.black)),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 30, 20, 10),
              child: Text("Featured Venues",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Serif')),
            ),

            // DYNAMIC SECTION: Replaces static hall cards
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: halls.isEmpty
                  ? const Center(child: CircularProgressIndicator()) // Shows while loading from Firebase
                  : Column(
                children: halls.map((hall) => _modernHallCard(
                  context,
                  hall.title,
                  hall.mainImage,
                  hall.price,
                  hall.description,
                  hall.capacity,
                )).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modernHallCard(BuildContext context, String title, String imagePath, String price, String desc, String capacity) {
    return Container(
      margin: const EdgeInsets.only(bottom: 25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Stack(
              children: [
                // Error handling for images added in Firestore
                Image.asset(
                  imagePath,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                      height: 200,
                      color: Colors.grey[200],
                      child: const Icon(Icons.image, size: 50, color: Colors.grey)
                  ),
                ),
                Positioned(
                  top: 15,
                  right: 15,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
                    child: Text(
                        price.startsWith("RM") ? price : "RM $price",
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Serif')),
                    Row(
                      children: [
                        const Icon(Icons.people_outline, size: 18, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(capacity, style: const TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(desc, style: const TextStyle(color: Colors.grey, height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 15),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => context.push('/login'),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.black),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text("View Details", style: TextStyle(color: Colors.black)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}