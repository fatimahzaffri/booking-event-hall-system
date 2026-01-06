import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../booking_provider.dart';

class BookingHistoryScreen extends StatelessWidget {
  const BookingHistoryScreen({super.key});

  void _showCancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Cancel Booking?"),
        content: const Text("This will remove your reservation."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("No")),
          ElevatedButton(
            onPressed: () {
              Provider.of<BookingProvider>(context, listen: false).resetSession();
              Navigator.pop(context);
            },
            child: const Text("Yes, Cancel"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final booking = Provider.of<BookingProvider>(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => context.go('/user-home')),
        title: const Text("Booking History"),
      ),
      body: booking.bookingId.isEmpty
          ? const Center(child: Text("No Bookings Found"))
          : Padding(
        padding: const EdgeInsets.all(20.0),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(border: Border.all(color: Colors.black), borderRadius: BorderRadius.circular(15)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Booking ID : ${booking.bookingId}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              Text("Hall : ${booking.hallName}"),
              Text("Date : ${DateFormat('dd/MM/yyyy').format(booking.bookingDate!)}"),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => context.push('/details/${booking.hallName}'),
                    child: const Text("Edit"),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () => _showCancelDialog(context),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC8F5C9)),
                    child: const Text("Cancel"),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}