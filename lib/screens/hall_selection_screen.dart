import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../app_drawer.dart';
import '../user_provider.dart';
import '../booking_provider.dart';
import '../hall_provider.dart';

class HallSelectionScreen extends StatefulWidget {
  final bool isGuest;
  const HallSelectionScreen({super.key, required this.isGuest});

  @override
  State<HallSelectionScreen> createState() => _HallSelectionScreenState();
}

class _HallSelectionScreenState extends State<HallSelectionScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProv = Provider.of<UserProvider>(context);
    // This watches the HallProvider Stream for real-time updates
    final hallProv = Provider.of<HallProvider>(context);
    final isAdmin = userProv.isAdmin;

    // Filter halls based on search query (Dynamic from Firestore)
    final filteredHalls = hallProv.halls.where((hall) {
      final titleMatch = hall.title.toLowerCase().contains(_searchQuery);
      final capMatch = hall.capacity.toLowerCase().contains(_searchQuery);
      return titleMatch || capMatch;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text("Event Hall",
            style: TextStyle(fontFamily: 'Serif', fontWeight: FontWeight.bold, color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          if (isAdmin)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: Center(child: Text("ADMIN", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))),
            ),
          if (!widget.isGuest)
            IconButton(
              icon: const Icon(Icons.logout_rounded),
              onPressed: () {
                userProv.logout();
                context.go('/');
              },
            ),
        ],
      ),
      drawer: widget.isGuest ? null : const AppDrawer(),
      body: Column(
        children: [
          // Header Section
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!widget.isGuest)
                  Text("Hello, ${userProv.userName}",
                      style: const TextStyle(fontSize: 16, color: Colors.blueGrey, fontWeight: FontWeight.w500)),
                const Text("Find your hall",
                    style: TextStyle(fontSize: 28, fontFamily: 'Serif', fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                _buildSearchBar(),
              ],
            ),
          ),

          // Dynamic List Section
          Expanded(
            child: filteredHalls.isEmpty
                ? const Center(child: Text("No halls found matching your search."))
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredHalls.length,
              itemBuilder: (context, index) => _hallCard(context, filteredHalls[index], isAdmin),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: "Search name or capacity...",
        prefixIcon: const Icon(Icons.search, color: Colors.black54),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        filled: true,
        fillColor: const Color(0xFFF1F3F4),
      ),
    );
  }

  Widget _hallCard(BuildContext context, Hall hall, bool isAdmin) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Section
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(flex: 2, child: _buildImage(hall.mainImage, 120)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    children: [
                      // Safely display thumbnails from Firestore array
                      if (hall.thumbnails.isNotEmpty) _smallImage(hall.thumbnails[0]),
                      const SizedBox(height: 8),
                      if (hall.thumbnails.length > 1) _smallImage(hall.thumbnails[1]),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Hall Info Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(hall.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Serif')),
                const SizedBox(height: 5),
                Text(hall.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.grey)),
                const Divider(height: 25),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Capacity: ${hall.capacity}", style: const TextStyle(fontWeight: FontWeight.bold)),
                        // Clean price logic: Checks if "RM" is already in the string
                        Text(
                            hall.price.startsWith("RM") ? "From: ${hall.price}" : "From: RM ${hall.price}",
                            style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () {
                        if (widget.isGuest) {
                          context.push('/login');
                        } else if (isAdmin) {
                          context.push('/admin/edit-hall/${hall.title}');
                        } else {
                          context.read<BookingProvider>().resetSession();
                          context.push('/details/${hall.title}');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isAdmin ? Colors.red : Colors.black,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(isAdmin ? "Edit Hall" : "Book Now"),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage(String path, double height) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.asset(
        path,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            Container(color: Colors.grey[200], height: height, child: const Icon(Icons.image, color: Colors.grey)),
      ),
    );
  }

  Widget _smallImage(String path) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.asset(
        path,
        height: 56,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            Container(color: Colors.grey[100], height: 56, child: const Icon(Icons.image, size: 15, color: Colors.grey)),
      ),
    );
  }
}