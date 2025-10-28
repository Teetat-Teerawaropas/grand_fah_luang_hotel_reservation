import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/room_model.dart';
import '../models/booking_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fetch available rooms based on check-in and check-out dates
  Future<List<Room>> fetchAvailableRooms(DateTime checkIn, DateTime checkOut) async {
    try {
      // Get all rooms with status 'available'
      QuerySnapshot roomSnapshot = await _firestore
          .collection('rooms')
          .where('status', isEqualTo: 'available')
          .get();

      List<Room> availableRooms = [];

      for (var doc in roomSnapshot.docs) {
        Room room = Room.fromFirestore(doc);

        // Check if room is already booked for the selected dates
        bool isBooked = await _isRoomBooked(room.id, checkIn, checkOut);

        if (!isBooked) {
          availableRooms.add(room);
        }
      }

      return availableRooms;
    } catch (e) {
      print('Error fetching rooms: $e');
      return [];
    }
  }

  // Check if a room is already booked for the given dates
  Future<bool> _isRoomBooked(String roomId, DateTime checkIn, DateTime checkOut) async {
    try {
      QuerySnapshot bookingSnapshot = await _firestore
          .collection('bookings')
          .where('roomId', isEqualTo: roomId)
          .where('status', whereIn: ['confirmed', 'pending']).get();

      for (var doc in bookingSnapshot.docs) {
        Booking booking = Booking.fromFirestore(doc);

        // Check for date overlap
        if ((checkIn.isBefore(booking.checkOut) && checkOut.isAfter(booking.checkIn))) {
          return true; // Room is booked
        }
      }

      return false; // Room is available
    } catch (e) {
      print('Error checking booking: $e');
      return true; // Assume booked on error for safety
    }
  }

  // Calculate number of rooms needed based on people and room capacity
  int calculateRoomsNeeded(int people, int capacity) {
    if (capacity == 0) return 0;
    return (people / capacity).ceil();
  }

  // Create a new booking in Firestore
  Future<String?> createBooking(Booking booking) async {
    try {
      DocumentReference docRef = await _firestore
          .collection('bookings')
          .add(booking.toMap());

      print('Booking created with ID: ${docRef.id}');
      return docRef.id;
    } catch (e) {
      print('Error creating booking: $e');
      return null;
    }
  }

  // Get all bookings (for admin purposes)
  Future<List<Booking>> getAllBookings() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('bookings')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => Booking.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error fetching bookings: $e');
      return [];
    }
  }

  // Get booking by ID
  Future<Booking?> getBookingById(String bookingId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('bookings')
          .doc(bookingId)
          .get();

      if (doc.exists) {
        return Booking.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error fetching booking: $e');
      return null;
    }
  }

  // Get all rooms (for admin purposes)
  Future<List<Room>> getAllRooms() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('rooms').get();
      return snapshot.docs.map((doc) => Room.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error fetching rooms: $e');
      return [];
    }
  }
}
