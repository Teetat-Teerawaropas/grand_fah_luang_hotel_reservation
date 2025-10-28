/**
 * Google Apps Script for Grand Fah Luang Hotel Booking System
 * 
 * Setup Instructions:
 * 1. Create a Google Sheet named "Hotel Bookings"
 * 2. Create a sheet tab named "Bookings"
 * 3. Add headers: Booking ID, Guest Name, Phone, Email, Room Type, Check-in, Check-out, Guests, Status, Created At
 * 4. Go to Extensions > Apps Script
 * 5. Paste this code
 * 6. Deploy as Web App (Execute as: Me, Access: Anyone)
 * 7. Copy the Web App URL to lib/services/booking_service.dart
 */

function doPost(e) {
  try {
    // Parse the incoming data
    const data = JSON.parse(e.postData.contents);
    
    // Get your Sheet ID from the URL
    // https://docs.google.com/spreadsheets/d/YOUR_SHEET_ID/edit
    // Replace YOUR_SHEET_ID below
    const SHEET_ID = "YOUR_SHEET_ID";
    
    // Open your Google Sheet
    const sheet = SpreadsheetApp.openById(SHEET_ID).getSheetByName("Bookings");
    
    // If sheet doesn't exist, create it
    if (!sheet) {
      const ss = SpreadsheetApp.openById(SHEET_ID);
      const newSheet = ss.insertSheet("Bookings");
      
      // Add headers
      newSheet.appendRow([
        "Booking ID",
        "Guest Name",
        "Phone",
        "Email",
        "Room Type",
        "Check-in",
        "Check-out",
        "Guests",
        "Status",
        "Created At"
      ]);
      
      // Format headers
      const headerRange = newSheet.getRange(1, 1, 1, 10);
      headerRange.setFontWeight("bold");
      headerRange.setBackground("#4285F4");
      headerRange.setFontColor("#FFFFFF");
    }
    
    const targetSheet = sheet || SpreadsheetApp.openById(SHEET_ID).getSheetByName("Bookings");
    
    // Add booking to sheet
    targetSheet.appendRow([
      data.bookingId,
      data.firstName + " " + data.lastName,
      data.phone,
      data.email,
      data.roomType,
      data.checkIn,
      data.checkOut,
      data.numPeople,
      "Confirmed",
      new Date().toISOString()
    ]);
    
    // Send confirmation email
    sendConfirmationEmail(data);
    
    // Return success response
    return ContentService.createTextOutput(JSON.stringify({
      success: true,
      message: "Booking created successfully"
    })).setMimeType(ContentService.MimeType.JSON);
    
  } catch (error) {
    Logger.log("Error: " + error.toString());
    
    return ContentService.createTextOutput(JSON.stringify({
      success: false,
      message: error.toString()
    })).setMimeType(ContentService.MimeType.JSON);
  }
}

/**
 * Send confirmation email to guest
 */
function sendConfirmationEmail(data) {
  const emailSubject = "🏨 Grand Fah Luang Hotel - Booking Confirmation";
  
  const emailBody = `
Dear ${data.firstName} ${data.lastName},

Thank you for choosing Grand Fah Luang Hotel!

Your booking has been confirmed with the following details:

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📋 BOOKING DETAILS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Booking ID: ${data.bookingId}
Room Type: ${data.roomType}
Number of Rooms: ${data.numRooms}
Number of Guests: ${data.numPeople}

Check-in: ${data.checkIn}
Check-out: ${data.checkOut}

Total Price: ฿${data.totalPrice}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
ℹ️ IMPORTANT INFORMATION
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

• Check-in time: 14:00
• Check-out time: 12:00
• Valid ID required at check-in
• Payment accepted at the hotel
• Cancellation policy: Free cancellation up to 48 hours before check-in

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📞 CONTACT US
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Phone: +66 (0) 12 345 6789
Email: grandfahluang@hotel.com
Website: www.grandfahluanghotel.com

If you have any questions or need to make changes to your booking,
please contact us using your Booking ID: ${data.bookingId}

We look forward to welcoming you!

Best regards,
Grand Fah Luang Hotel Team

---
This is an automated email. Please do not reply directly to this message.
  `;
  
  // Send email
  MailApp.sendEmail({
    to: data.email,
    subject: emailSubject,
    body: emailBody
  });
  
  Logger.log("Confirmation email sent to: " + data.email);
}

/**
 * Test function - run this to verify the script works
 */
function testBooking() {
  const testData = {
    postData: {
      contents: JSON.stringify({
        bookingId: "TEST001",
        firstName: "John",
        lastName: "Doe",
        phone: "0812345678",
        email: "your-email@example.com", // Replace with your email for testing
        roomType: "Deluxe",
        checkIn: "2025-11-01",
        checkOut: "2025-11-03",
        numPeople: 2,
        numRooms: 1,
        totalPrice: 5000,
        status: "confirmed",
        createdAt: new Date().toISOString()
      })
    }
  };
  
  const result = doPost(testData);
  Logger.log("Test result: " + result.getContent());
}

/**
 * Get all bookings (useful for admin dashboard)
 */
function getAllBookings() {
  const SHEET_ID = "YOUR_SHEET_ID";
  const sheet = SpreadsheetApp.openById(SHEET_ID).getSheetByName("Bookings");
  
  if (!sheet) {
    return [];
  }
  
  const data = sheet.getDataRange().getValues();
  const headers = data[0];
  const bookings = [];
  
  for (let i = 1; i < data.length; i++) {
    const booking = {};
    for (let j = 0; j < headers.length; j++) {
      booking[headers[j]] = data[i][j];
    }
    bookings.push(booking);
  }
  
  return bookings;
}

/**
 * Send reminder email (can be set up as a time-based trigger)
 */
function sendCheckInReminders() {
  const SHEET_ID = "YOUR_SHEET_ID";
  const sheet = SpreadsheetApp.openById(SHEET_ID).getSheetByName("Bookings");
  
  if (!sheet) {
    return;
  }
  
  const data = sheet.getDataRange().getValues();
  const today = new Date();
  const tomorrow = new Date(today);
  tomorrow.setDate(tomorrow.getDate() + 1);
  
  // Check bookings starting from row 2 (skip header)
  for (let i = 1; i < data.length; i++) {
    const checkInDate = new Date(data[i][5]); // Check-in column
    
    // If check-in is tomorrow, send reminder
    if (checkInDate.toDateString() === tomorrow.toDateString()) {
      const guestName = data[i][1];
      const email = data[i][3];
      const bookingId = data[i][0];
      const roomType = data[i][4];
      
      const subject = "🏨 Check-in Reminder - Grand Fah Luang Hotel";
      const body = `
Dear ${guestName},

This is a friendly reminder that your check-in at Grand Fah Luang Hotel is tomorrow!

Booking ID: ${bookingId}
Room Type: ${roomType}
Check-in Date: ${checkInDate.toDateString()}
Check-in Time: 14:00

Please have your booking confirmation and valid ID ready at check-in.

We look forward to welcoming you!

Best regards,
Grand Fah Luang Hotel Team
      `;
      
      MailApp.sendEmail(email, subject, body);
      Logger.log("Reminder sent to: " + email);
    }
  }
}
