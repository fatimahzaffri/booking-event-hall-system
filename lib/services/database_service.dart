import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // 1. SAVE A BOOKING
  Future<void> saveBooking({
    required String userId,
    required String hallName,
    required String date,
    required double totalPrice,
  }) async {
    try {
      await _db.collection('bookings').add({
        'userId': userId,
        'hallName': hallName,
        'bookingDate': date,
        'totalPrice': totalPrice,
        'timestamp': FieldValue.serverTimestamp(), // Exact time of booking
        'status': 'Confirmed',
      });
      print("Booking Saved!");
    } catch (e) {
      print("Error saving booking: $e");
    }
  }
  Future<void> deleteBooking(String docId) async {
    try {
      await _db.collection('bookings').doc(docId).delete();
    } catch (e) {
      print("Error deleting booking: $e");
      rethrow;
    }
  }
  Future<void> addHall(Map<String, dynamic> hallData) async {
    await FirebaseFirestore.instance.collection('halls').add(hallData);
  }

// 2. Get a live stream of all halls
  Stream<QuerySnapshot> getHallsStream() {
    return _db.collection('halls').snapshots();
  }
  Future<void> updateHall(String docId, Map<String, dynamic> updatedData) async {
    try {
      await _db.collection('halls').doc(docId).update(updatedData);
    } catch (e) {
      print("Error updating hall: $e");
      rethrow;
    }
  }
  Future<void> deleteHall(String docId) async {
    await _db.collection('halls').doc(docId).delete();
  }

  // 2. GET BOOKING HISTORY FOR A USER
  Stream<QuerySnapshot> getUserBookings(String userId) {
    return _db
        .collection('bookings')
        .where('userId', isEqualTo: userId)
        .snapshots();
  }
  Stream<QuerySnapshot> getUsersStream() {
    return _db.collection('users').snapshots();
  }
}
