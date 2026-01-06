import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Hall {
  final String id; // Added to handle Firestore updates
  final String title;
  final String description;
  final String capacity;
  final String price;
  final String mainImage;
  final List<String> thumbnails;
  final int priority;

  Hall({
    required this.id,
    required this.title,
    required this.description,
    required this.capacity,
    required this.price,
    required this.mainImage,
    required this.thumbnails,
    required this.priority,
  });

  factory Hall.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Hall(
      id: doc.id,
      title: data['title'] ?? 'Unnamed Hall',
      description: data['description'] ?? '',
      capacity: data['capacity']?.toString() ?? '0',
      price: data['price']?.toString() ?? '0',
      mainImage: data['mainImage'] ?? 'assets/images/default.jpg',
      thumbnails: List<String>.from(data['thumbnails'] ?? []),
      priority: data['priority'] ?? 99,
    );
  }
}

class HallProvider with ChangeNotifier {
  List<Hall> _halls = [];
  List<Hall> get halls => _halls;

  HallProvider() {
    _listenToHalls();
  }

  void _listenToHalls() {
    FirebaseFirestore.instance.collection('halls').snapshots().listen((snapshot) {
      List<Hall> fetchedHalls = snapshot.docs.map((doc) => Hall.fromFirestore(doc)).toList();

      // 4. THE FIX: Sort the list by priority (1, 2, 3...)
      fetchedHalls.sort((a, b) => a.priority.compareTo(b.priority));

      _halls = fetchedHalls;
      notifyListeners();
    });
  }

  // 1. FIXED: Added this for your initState()
  Hall? getHallByTitle(String title) {
    try {
      return _halls.firstWhere((h) => h.title == title);
    } catch (e) {
      return null;
    }
  }

  // 2. FIXED: Added this for your _saveChanges()
  Future<void> updateHallDetails(String title, String desc, String cap, String price) async {
    final hall = getHallByTitle(title);
    if (hall != null) {
      await FirebaseFirestore.instance.collection('halls').doc(hall.id).update({
        'description': desc,
        'capacity': cap,
        'price': price,
      });
      // The Stream in _listenToHalls will automatically trigger notifyListeners()
    }
  }
}