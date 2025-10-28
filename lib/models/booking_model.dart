import 'package:cloud_firestore/cloud_firestore.dart';

class Booking {
  final String? bookingId;
  final String roomType;
  final String roomId;
  final DateTime checkIn;
  final DateTime checkOut;
  final int numPeople;
  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final String status;
  final DateTime createdAt;
  final double totalPrice;
  final int numRooms;

  Booking({
    this.bookingId,
    required this.roomType,
    required this.roomId,
    required this.checkIn,
    required this.checkOut,
    required this.numPeople,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
    this.status = 'confirmed',
    DateTime? createdAt,
    required this.totalPrice,
    required this.numRooms,
  }) : createdAt = createdAt ?? DateTime.now();

  // Create Booking from Firestore document
  factory Booking.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Booking(
      bookingId: doc.id,
      roomType: data['roomType'] ?? '',
      roomId: data['roomId'] ?? '',
      checkIn: (data['checkIn'] as Timestamp).toDate(),
      checkOut: (data['checkOut'] as Timestamp).toDate(),
      numPeople: data['numPeople'] ?? 0,
      firstName: data['firstName'] ?? '',
      lastName: data['lastName'] ?? '',
      phone: data['phone'] ?? '',
      email: data['email'] ?? '',
      status: data['status'] ?? 'confirmed',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      totalPrice: (data['totalPrice'] ?? 0).toDouble(),
      numRooms: data['numRooms'] ?? 1,
    );
  }

  // Convert Booking to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'roomType': roomType,
      'roomId': roomId,
      'checkIn': Timestamp.fromDate(checkIn),
      'checkOut': Timestamp.fromDate(checkOut),
      'numPeople': numPeople,
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'email': email,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
      'totalPrice': totalPrice,
      'numRooms': numRooms,
    };
  }

  // Convert to JSON for Google Apps Script
  Map<String, dynamic> toJson() {
    return {
      'bookingId': bookingId ?? '',
      'roomType': roomType,
      'checkIn': checkIn.toIso8601String().split('T')[0],
      'checkOut': checkOut.toIso8601String().split('T')[0],
      'numPeople': numPeople,
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'email': email,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'totalPrice': totalPrice,
      'numRooms': numRooms,
    };
  }
}
