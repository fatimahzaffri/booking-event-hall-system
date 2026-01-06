import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../booking_provider.dart';

class BookingSuccessScreen extends StatelessWidget {
  const BookingSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // This pulls the ID we just set in the Summary Screen
    final bookingId = Provider.of<BookingProvider>(context).bookingId;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: Colors.black),
          onPressed: () {}, // Optional: Open drawer
        ),
        title: const Text("Event Space Manager", style: TextStyle(color: Colors.black)),
        bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(color: Colors.black)
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                  "Booking\nSuccessful!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 48,
                      fontFamily: 'Serif',
                      fontWeight: FontWeight.w500
                  )
              ),
              const SizedBox(height: 30),

              // --- Booking ID Banner ---
              Container(
                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 30),
                decoration: BoxDecoration(
                  color: const Color(0xFFC8F5C9),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                    "Booking ID : ${bookingId.isEmpty ? 'N/A' : bookingId}",
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)
                ),
              ),
              const SizedBox(height: 30),

              const Text(
                  "Thank you for your booking.\nOfficial booking document will be sent to your email shortly.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.black87)
              ),
              const SizedBox(height: 50),

              // --- Navigation to History ---
              TextButton(
                onPressed: () => context.go('/history'),
                child: const Text(
                    "View My Bookings",
                    style: TextStyle(
                        fontSize: 18,
                        color: Colors.blueAccent,
                        decoration: TextDecoration.underline
                    )
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}