# 🏨 Grand Fah Luang Hotel - Room Reservation App

A beautiful and functional Flutter mobile application for hotel room reservations with Firebase Firestore integration and Google Sheets synchronization.

## 📱 Features

- **Date Selection**: Choose check-in and check-out dates
- **Guest Management**: Select number of guests
- **Smart Room Calculation**: Automatically calculates required rooms based on capacity
- **Room Types**: Standard, Deluxe, and Suite rooms
- **Real-time Availability**: Fetches available rooms from Firebase Firestore
- **Form Validation**: Complete validation for user information
- **Email Confirmation**: Automatic email confirmation via Google Apps Script
- **Google Sheets Integration**: Bookings are logged to Google Sheets
- **Responsive Design**: Works on both Android and iOS

## 🏗️ Project Structure

```
lib/
├── main.dart                      # App entry point with Firebase initialization
├── firebase_options.dart          # Firebase configuration
├── pages/
│   ├── home_page.dart            # Date selection and guest count
│   ├── room_selection_page.dart  # Display available rooms
│   ├── booking_form_page.dart    # Collect guest information
│   └── confirmation_page.dart    # Show booking confirmation
├── models/
│   ├── room_model.dart           # Room data model
│   └── booking_model.dart        # Booking data model
├── services/
│   ├── firestore_service.dart    # Firebase Firestore operations
│   └── booking_service.dart      # Booking logic and Google Sheets API
└── widgets/
    └── room_card.dart            # Reusable room card widget
```

## 🚀 Getting Started

### Prerequisites

- Flutter SDK (3.9.2 or higher)
- Firebase account
- Google Cloud Project
- Google Apps Script for email notifications

### Installation

1. **Clone or download this project**

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup** (Already configured for project: low-code-f0256)
   - Firebase is already initialized in this project
   - Check `firebase_options.dart` for configuration

4. **Create Firestore Collections**

   Create a `rooms` collection with sample documents:
   ```json
   {
     "type": "Standard",
     "capacity": 2,
     "price": 1500,
     "status": "available",
     "description": "Comfortable room with essential amenities",
     "imageUrl": "https://your-image-url.com/standard.jpg"
   }
   ```

   ```json
   {
     "type": "Deluxe",
     "capacity": 3,
     "price": 2500,
     "status": "available",
     "description": "Spacious room with premium amenities and city view",
     "imageUrl": "https://your-image-url.com/deluxe.jpg"
   }
   ```

   ```json
   {
     "type": "Suite",
     "capacity": 4,
     "price": 4000,
     "status": "available",
     "description": "Luxurious suite with separate living area and panoramic view",
     "imageUrl": "https://your-image-url.com/suite.jpg"
   }
   ```

5. **Setup Google Apps Script**

   a. Create a new Google Sheet named "Hotel Bookings"
   
   b. Add these column headers in row 1:
      - Booking ID
      - Guest Name
      - Phone
      - Email
      - Room Type
      - Check-in
      - Check-out
      - Guests
      - Status
      - Created At

   c. Go to Extensions > Apps Script
   
   d. Replace the code with:
   ```javascript
   function doPost(e) {
     try {
       // Parse the incoming data
       const data = JSON.parse(e.postData.contents);
       
       // Open your Google Sheet (replace with your Sheet ID)
       const sheet = SpreadsheetApp.openById("YOUR_SHEET_ID").getSheetByName("Bookings");
       
       // Add booking to sheet
       sheet.appendRow([
         data.bookingId,
         data.firstName + " " + data.lastName,
         data.phone,
         data.email,
         data.roomType,
         data.checkIn,
         data.checkOut,
         data.numPeople,
         "Confirmed",
         new Date()
       ]);
       
       // Send confirmation email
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

If you have any questions, please contact us at:
📞 +66 (0) 12 345 6789
📧 grandfahluang@hotel.com

We look forward to welcoming you!

Best regards,
Grand Fah Luang Hotel Team
       `;
       
       MailApp.sendEmail(data.email, emailSubject, emailBody);
       
       return ContentService.createTextOutput(JSON.stringify({
         success: true,
         message: "Booking created successfully"
       })).setMimeType(ContentService.MimeType.JSON);
       
     } catch (error) {
       return ContentService.createTextOutput(JSON.stringify({
         success: false,
         message: error.toString()
       })).setMimeType(ContentService.MimeType.JSON);
     }
   }
   ```

   e. Deploy as Web App:
      - Click "Deploy" > "New deployment"
      - Choose "Web app"
      - Execute as: "Me"
      - Who has access: "Anyone"
      - Click "Deploy"
      - Copy the Web App URL

6. **Configure Google Apps Script URL**
   
   Open `lib/services/booking_service.dart` and replace:
   ```dart
   static const String googleScriptUrl = 'YOUR_GOOGLE_APPS_SCRIPT_WEB_APP_URL';
   ```
   with your actual Web App URL.

7. **Run the app**
   ```bash
   flutter run
   ```

## 🔥 Firebase Security Rules

Add these security rules to your Firestore:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Rooms collection - read only for users
    match /rooms/{roomId} {
      allow read: if true;
      allow write: if false; // Only admins via console
    }
    
    // Bookings collection
    match /bookings/{bookingId} {
      allow read: if true;
      allow create: if true;
      allow update, delete: if false; // Only admins
    }
  }
}
```

## 📊 Firestore Data Structure

### Rooms Collection
```
rooms/
  └── {roomId}
      ├── type: string
      ├── capacity: number
      ├── price: number
      ├── status: string
      ├── description: string
      └── imageUrl: string (optional)
```

### Bookings Collection
```
bookings/
  └── {bookingId}
      ├── roomType: string
      ├── roomId: string
      ├── checkIn: timestamp
      ├── checkOut: timestamp
      ├── numPeople: number
      ├── numRooms: number
      ├── firstName: string
      ├── lastName: string
      ├── phone: string
      ├── email: string
      ├── status: string
      ├── totalPrice: number
      └── createdAt: timestamp
```

## 🎨 Customization

### Change Hotel Name
Edit `lib/main.dart`:
```dart
title: 'Your Hotel Name',
```

And `lib/pages/home_page.dart`:
```dart
'Your Hotel Name',
```

### Change Theme Colors
Edit `lib/main.dart`:
```dart
primaryColor: const Color(0xFF1E88E5), // Change this color
```

### Add More Room Types
1. Add new documents to the `rooms` collection in Firestore
2. Update the `_buildRoomTypeChip` method in `lib/widgets/room_card.dart` for custom colors

## 🧪 Testing

### Test the Workflow:
1. **Home Page**: Select dates and number of guests
2. **Room Selection**: View available rooms and select one
3. **Booking Form**: Fill in guest information
4. **Confirmation**: See booking confirmation with ID
5. **Email**: Check email for confirmation
6. **Google Sheet**: Verify booking appears in your sheet

## 📝 Key Features Implementation

### ✅ Automatic Room Calculation
The app calculates required rooms based on:
- Number of guests
- Room capacity
- Formula: `Math.ceil(guests / capacity)`

### ✅ Availability Check
- Queries Firestore for rooms with `status: 'available'`
- Checks existing bookings for date conflicts
- Only shows truly available rooms

### ✅ Form Validation
- Required field validation
- Email format validation
- Phone number format validation
- Date validation (no past dates, check-out after check-in)

### ✅ Multi-step Workflow
1. Date & guest selection
2. Room selection
3. Information collection
4. Confirmation & email

## 🛠️ Troubleshooting

### Firebase Connection Issues
- Verify `firebase_options.dart` is correctly configured
- Check Firebase project settings
- Ensure Firestore is enabled

### Google Apps Script Issues
- Verify the Web App URL is correct
- Check that deployment is set to "Anyone"
- Check Apps Script execution logs

### No Rooms Available
- Add room documents to Firestore `rooms` collection
- Ensure rooms have `status: 'available'`
- Check date selection (not in the past)

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  firebase_core: ^3.6.0
  cloud_firestore: ^5.4.4
  firebase_storage: ^12.3.4
  http: ^1.2.2
  intl: ^0.19.0
```

## 🤝 Support

For issues or questions:
- Check the documentation above
- Review Firebase console for errors
- Check Apps Script execution logs

## 📄 License

This project is created for educational purposes.

---

**Built with ❤️ using Flutter & Firebase**
