import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:math' as math;

class BookingProvider extends ChangeNotifier {
  // ---------------------------------------------------------------------------
  // 1. Current Booking Session State
  // ---------------------------------------------------------------------------
  String _hallName = "";
  String _eventType = "";
  DateTime? _bookingDate;
  String _timeSlot = "";
  List<String> _selectedAddOns = [];
  double _totalPrice = 0.0;
  String _bookingId = "";

  // ---------------------------------------------------------------------------
  // 2. Getters
  // ---------------------------------------------------------------------------
  String get hallName => _hallName;
  String get eventType => _eventType;
  DateTime? get bookingDate => _bookingDate;
  String get timeSlot => _timeSlot;
  List<String> get selectedAddOns => _selectedAddOns;
  double get totalPrice => _totalPrice;
  String get bookingId => _bookingId;

  // Formatted date helper
  String get formattedDate => _bookingDate != null
      ? DateFormat('dd/MM/yyyy').format(_bookingDate!)
      : "Not Selected";

  // ---------------------------------------------------------------------------
  // 3. Setters & Actions
  // ---------------------------------------------------------------------------

  /// Sets all details from the booking flow at once
  void setBookingDetails({
    required String hall,
    required String event,
    required DateTime date,
    required String slot,
    required List<String> addons,
    required double total,
  }) {
    _hallName = hall;
    _eventType = event;
    _bookingDate = date;
    _timeSlot = slot;
    _selectedAddOns = addons;
    _totalPrice = total;
    notifyListeners();
  }

  /// Generates a unique ID (e.g., 12345AB)
  void generateBookingId() {
    if (_bookingId.isNotEmpty) return; // Prevent regenerating if already exists

    final random = math.Random();
    const letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

    String digits = List.generate(5, (_) => random.nextInt(10).toString()).join();
    String chars = List.generate(2, (_) => letters[random.nextInt(letters.length)]).join();

    _bookingId = "$digits$chars";
    notifyListeners();
  }

  /// Clears the current session so a new booking can start
  void resetSession() {
    _hallName = "";
    _eventType = "";
    _bookingDate = null;
    _timeSlot = "";
    _selectedAddOns = [];
    _totalPrice = 0.0;
    _bookingId = "";
    notifyListeners();
  }

// ---------------------------------------------------------------------------
// 4. Admin Logic (Optional)
// ---------------------------------------------------------------------------
// Note: Since we moved History to Firestore Streams, we no longer need
// to manually manage a List<BookingRecord> here. Firestore handles it!
}