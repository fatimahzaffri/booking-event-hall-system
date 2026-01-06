import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';

// --- ADD THESE TWO IMPORTS ---
import '../user_provider.dart';
import '../services/database_service.dart';
import '../booking_provider.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch lets the UI update if values change
    final booking = context.watch<BookingProvider>();

    String formattedDate = booking.bookingDate != null
        ? DateFormat('dd / MM / yyyy (E)').format(booking.bookingDate!)
        : "N/A";

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Booking Summary", style: TextStyle(fontFamily: 'Serif')),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.black12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Hall : ${booking.hallName}", style: const TextStyle(fontSize: 18, fontFamily: 'Serif')),
                  const SizedBox(height: 8),
                  Text("Date : $formattedDate", style: const TextStyle(fontSize: 18, fontFamily: 'Serif')),
                  const SizedBox(height: 8),
                  Text("Time : ${booking.timeSlot}", style: const TextStyle(fontSize: 18, fontFamily: 'Serif')),
                  const SizedBox(height: 15),

                  Text("Event : ${booking.eventType}",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Serif')),
                  const Divider(color: Colors.black26),

                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      "Total : RM ${NumberFormat('#,###').format(booking.totalPrice)}.00",
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Serif'),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // --- CONFIRM BUTTON ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  // read is used inside functions/callbacks
                  final bookingProv = context.read<BookingProvider>();
                  final userProv = context.read<UserProvider>();
                  final dbService = DatabaseService();

                  // 1. Generate the ID
                  bookingProv.generateBookingId();

                  // 2. Show loading spinner
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => const Center(child: CircularProgressIndicator()),
                  );

                  try {
                    // 3. Save to Firebase
                    await dbService.saveBooking(
                      userId: userProv.userName,
                      hallName: bookingProv.hallName,
                      date: DateFormat('dd/MM/yyyy').format(bookingProv.bookingDate!),
                      totalPrice: bookingProv.totalPrice,
                    );

                    // 4. Success! Close dialog and go to success screen
                    if (context.mounted) {
                      Navigator.pop(context); // Close loading dialog
                      context.go('/booking-success');
                    }
                  } catch (e) {
                    // Handle errors (like no internet)
                    if (context.mounted) Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Error saving booking: $e")),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC8F5C9),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Colors.black12),
                  ),
                ),
                child: const Text("Confirm Booking",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Serif')),
              ),
            ),

            const SizedBox(height: 20),

            TextButton(
              onPressed: () => context.pop(),
              child: const Text("Edit booking details",
                  style: TextStyle(color: Colors.blue, decoration: TextDecoration.underline, fontFamily: 'Serif')),
            )
          ],
        ),
      ),
    );
  }
}