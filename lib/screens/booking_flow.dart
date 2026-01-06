import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../booking_provider.dart';
import '../hall_provider.dart'; // Ensure this is imported

class BookingFlow extends StatefulWidget {
  final String hallName;
  const BookingFlow({super.key, required this.hallName});

  @override
  State<BookingFlow> createState() => _BookingFlowState();
}

class _BookingFlowState extends State<BookingFlow> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final existingBooking = Provider.of<BookingProvider>(context, listen: false);
      if (existingBooking.hallName == widget.hallName) {
        setState(() {
          _selectedEvent = existingBooking.eventType;
          _selectedDate = existingBooking.bookingDate ?? DateTime.now();
          _selectedTimeSlot = existingBooking.timeSlot;
          _selectedAddOns.clear();
          _selectedAddOns.addAll(existingBooking.selectedAddOns);
          if (_selectedAddOns.isNotEmpty) _showAddOns = true;
        });
      }
    });
  }

  // State variables
  String _selectedEvent = "Wedding";
  DateTime _selectedDate = DateTime.now();
  String _selectedTimeSlot = "Whole Day (8:00AM - 10:30PM)";
  final Set<String> _selectedAddOns = {};
  bool _showAddOns = false;
  final ScrollController _scrollController = ScrollController();

  // FIX: Dynamic Pricing logic using HallProvider
  double _calculateTotal(Hall? hall) {
    if (hall == null) return 0.0;

    // Parse the string price from Firestore to a double
    double hallBasePrice = double.tryParse(hall.price.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
    double total = 0;

    if (_selectedEvent == "Wedding") {
      total += 11500.0;
    } else {
      if (_selectedTimeSlot.contains("Whole")) {
        total += hallBasePrice;
      } else {
        total += (hallBasePrice / 2);
      }
    }

    final Map<String, double> addonPrices = {
      "Catering": 5000.0, "Decoration": 1500.0, "Management": 1500.0, "Vendors": 1500.0
    };

    for (var addon in _selectedAddOns) {
      total += addonPrices[addon] ?? 0;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    // FIX: Look up the real hall data from the Provider (Firestore)
    final hallProv = context.watch<HallProvider>();
    final currentHall = hallProv.getHallByTitle(widget.hallName);

    if (currentHall == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => context.go('/user-home'),
        ),
        title: const Text("Event Space Manager", style: TextStyle(fontFamily: 'Serif')),
        bottom: const PreferredSize(preferredSize: Size.fromHeight(1), child: Divider(color: Colors.black)),
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(currentHall.title, style: const TextStyle(fontSize: 32, fontFamily: 'Serif')),
            const SizedBox(height: 15),

            // FIX: Using images directly from Firestore object
            _buildGallery(currentHall.mainImage, currentHall.thumbnails),
            const SizedBox(height: 25),

            const Text("Event Selection", style: TextStyle(fontSize: 20, color: Colors.grey, fontFamily: 'Serif')),
            const SizedBox(height: 10),
            _selectionCard("Wedding", "Full package with catering & sound", "RM 11,500"),
            _selectionCard("Others", "Flexible booking for seminars/parties", "RM ${currentHall.price}"),

            const SizedBox(height: 25),
            const Text("Date & Time Slot", style: TextStyle(fontSize: 20, color: Colors.grey, fontFamily: 'Serif')),
            const SizedBox(height: 10),
            _buildDateTimeSection(),

            const SizedBox(height: 25),
            _buildAddOnsHeader(),
            if (_showAddOns) _buildAddOnsGrid(),

            const SizedBox(height: 30),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                  "Total : RM ${NumberFormat('#,###').format(_calculateTotal(currentHall))}.00",
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Serif')
              ),
            ),
            const SizedBox(height: 20),
            _buildSubmitButton(currentHall),
          ],
        ),
      ),
    );
  }

  // --- Helper Methods (Layout Unchanged) ---

  Widget _buildGallery(String main, List<String> thumbs) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(main, height: 180, width: double.infinity, fit: BoxFit.cover,
              errorBuilder: (context, e, s) => Container(height: 180, width: double.infinity, color: Colors.grey[200], child: const Icon(Icons.image))),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: thumbs.map((path) => ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Image.asset(path, width: 75, height: 60, fit: BoxFit.cover,
                errorBuilder: (context, e, s) => Container(width: 75, height: 60, color: Colors.grey[200])),
          )).toList(),
        )
      ],
    );
  }

  Widget _selectionCard(String title, String desc, String price) {
    bool isSelected = _selectedEvent == title;
    return GestureDetector(
      onTap: () => setState(() => _selectedEvent = title),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black, width: isSelected ? 2 : 1),
          borderRadius: BorderRadius.circular(12),
          color: isSelected ? const Color(0xFFE8F5E9) : Colors.white,
        ),
        child: Row(
          children: [
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(desc, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            )),
            Text(price, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildDateTimeSection() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 5,
          child: Container(
            height: 280,
            decoration: BoxDecoration(border: Border.all(color: Colors.black), borderRadius: BorderRadius.circular(8)),
            child: CalendarDatePicker(
              initialDate: _selectedDate,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
              onDateChanged: (date) => setState(() => _selectedDate = date),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 4,
          child: Column(
            children: [
              _timeSlotCard("Whole Day", "8:00AM - 10:30PM"),
              const SizedBox(height: 8),
              _timeSlotCard("Half Day", "4:00PM - 10:30PM"),
              const SizedBox(height: 8),
              _timeSlotCard("Half Day", "8:00AM - 2:30PM"),
            ],
          ),
        )
      ],
    );
  }

  Widget _timeSlotCard(String title, String time) {
    String uniqueKey = "$title ($time)";
    bool isSelected = _selectedTimeSlot == uniqueKey;
    return GestureDetector(
      onTap: () => setState(() => _selectedTimeSlot = uniqueKey),
      child: Container(
        padding: const EdgeInsets.all(10),
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.black),
          borderRadius: BorderRadius.circular(8),
          color: isSelected ? const Color(0xFFE8F5E9) : Colors.white,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            Text(time, style: const TextStyle(fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildAddOnsHeader() {
    return Row(
      children: [
        const Text("Add Ons", style: TextStyle(fontSize: 20, color: Colors.grey, fontFamily: 'Serif')),
        const SizedBox(width: 10),
        IconButton(
          onPressed: () {
            setState(() => _showAddOns = !_showAddOns);
            if (_showAddOns) {
              Future.delayed(const Duration(milliseconds: 300), () {
                _scrollController.animateTo(_scrollController.position.maxScrollExtent,
                    duration: const Duration(milliseconds: 500), curve: Curves.ease);
              });
            }
          },
          icon: Container(
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.grey)),
            child: Icon(_showAddOns ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, size: 20, color: Colors.grey),
          ),
        )
      ],
    );
  }

  Widget _buildAddOnsGrid() {
    final addons = [
      {"id": "Catering", "title": "Catering Service", "price": "RM 5,000"},
      {"id": "Decoration", "title": "Hall Decorations", "price": "RM 1,500"},
      {"id": "Management", "title": "Management", "price": "RM 1,500"},
      {"id": "Vendors", "title": "Extra Vendors", "price": "RM 1,500"},
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.4,
      ),
      itemCount: addons.length,
      itemBuilder: (context, index) {
        final item = addons[index];
        bool isSelected = _selectedAddOns.contains(item["id"]);
        return GestureDetector(
          onTap: () => setState(() {
            isSelected ? _selectedAddOns.remove(item["id"]) : _selectedAddOns.add(item["id"]!);
          }),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.black),
              borderRadius: BorderRadius.circular(8),
              color: isSelected ? const Color(0xFFE8F5E9) : Colors.white,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item["title"]!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Align(alignment: Alignment.bottomRight, child: Text(item["price"]!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSubmitButton(Hall hall) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          Provider.of<BookingProvider>(context, listen: false).setBookingDetails(
            hall: widget.hallName,
            event: _selectedEvent,
            date: _selectedDate,
            slot: _selectedTimeSlot,
            addons: _selectedAddOns.toList(),
            total: _calculateTotal(hall),
          );
          context.push('/summary');
        },
        style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFC8F5C9),
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: const BorderSide(color: Colors.black12)
            )
        ),
        child: const Text("View Booking Summary", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }
}