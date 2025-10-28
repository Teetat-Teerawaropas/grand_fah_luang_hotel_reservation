import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/booking_model.dart';
import 'firestore_service.dart';

class BookingService {
  final FirestoreService _firestoreService = FirestoreService();
  
  // Replace this with your Google Apps Script Web App URL
  static const String googleScriptUrl = 'https://script.google.com/macros/s/AKfycbw798kCL-9Y259DlxE98znSl0pUiD9zP1bWrnm9pNBP_iPadIzvviJlgbYB7wBnBteP/exec';

  // Complete booking process: Save to Firestore and send to Google Sheet
  Future<Map<String, dynamic>> completeBooking(Booking booking) async {
    try {
      // Step 1: Save booking to Firestore
      String? bookingId = await _firestoreService.createBooking(booking);

      if (bookingId == null) {
        return {
          'success': false,
          'message': 'Failed to create booking in database'
        };
      }

      // Update booking with the generated ID
      Booking updatedBooking = Booking(
        bookingId: bookingId,
        roomType: booking.roomType,
        roomId: booking.roomId,
        checkIn: booking.checkIn,
        checkOut: booking.checkOut,
        numPeople: booking.numPeople,
        firstName: booking.firstName,
        lastName: booking.lastName,
        phone: booking.phone,
        email: booking.email,
        status: booking.status,
        createdAt: booking.createdAt,
        totalPrice: booking.totalPrice,
        numRooms: booking.numRooms,
      );

      // Step 2: Send booking to Google Apps Script
      bool sentToSheet = await sendBookingToGoogleSheet(updatedBooking);

      if (!sentToSheet) {
        return {
          'success': true,
          'bookingId': bookingId,
          'message': 'Booking created but failed to send confirmation email. Please contact the hotel.',
          'warning': true,
        };
      }

      // Step 3: Return success
      return {
        'success': true,
        'bookingId': bookingId,
        'message': 'Booking confirmed! A confirmation email has been sent to ${booking.email}',
      };
    } catch (e) {
      print('Error in completeBooking: $e');
      return {
        'success': false,
        'message': 'An error occurred while processing your booking: $e'
      };
    }
  }

  // Send booking data to Google Apps Script
  Future<bool> sendBookingToGoogleSheet(Booking booking) async {
    try {
      // Skip if URL is not configured
      if (googleScriptUrl == 'YOUR_GOOGLE_APPS_SCRIPT_WEB_APP_URL') {
        print('Warning: Google Apps Script URL not configured');
        return false;
      }

      final response = await http.post(
        Uri.parse(googleScriptUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(booking.toJson()),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        print('Booking sent to Google Sheet successfully');
        return true;
      } else {
        print('Failed to send to Google Sheet: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('Error sending to Google Sheet: $e');
      return false;
    }
  }

  // Validate booking data
  Map<String, dynamic> validateBooking({
    required DateTime checkIn,
    required DateTime checkOut,
    required int numPeople,
    required String firstName,
    required String lastName,
    required String phone,
    required String email,
  }) {
    List<String> errors = [];

    // Validate dates
    if (checkIn.isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
      errors.add('Check-in date cannot be in the past');
    }

    if (checkOut.isBefore(checkIn) || checkOut.isAtSameMomentAs(checkIn)) {
      errors.add('Check-out date must be after check-in date');
    }

    // Validate number of people
    if (numPeople < 1) {
      errors.add('Number of people must be at least 1');
    }

    // Validate name
    if (firstName.trim().isEmpty) {
      errors.add('First name is required');
    }

    if (lastName.trim().isEmpty) {
      errors.add('Last name is required');
    }

    // Validate phone
    if (phone.trim().isEmpty) {
      errors.add('Phone number is required');
    } else if (!RegExp(r'^[0-9]{9,10}$').hasMatch(phone.replaceAll('-', '').replaceAll(' ', ''))) {
      errors.add('Please enter a valid phone number');
    }

    // Validate email
    if (email.trim().isEmpty) {
      errors.add('Email is required');
    } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      errors.add('Please enter a valid email address');
    }

    return {
      'isValid': errors.isEmpty,
      'errors': errors,
    };
  }

  // Calculate total price
  double calculateTotalPrice(double pricePerNight, DateTime checkIn, DateTime checkOut, int numRooms) {
    int nights = checkOut.difference(checkIn).inDays;
    return pricePerNight * nights * numRooms;
  }
}
