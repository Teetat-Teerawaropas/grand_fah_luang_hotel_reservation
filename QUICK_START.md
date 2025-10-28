# 🚀 Quick Start Guide

## Run the App in 5 Steps

### 1️⃣ Add Sample Rooms (2 minutes)

Go to Firebase Console → Firestore Database → Create Collection `rooms`

Add these 3 documents:

**Standard Room:**
```
type: "Standard"
capacity: 2
price: 1500
status: "available"
description: "Comfortable room with essential amenities"
imageUrl: "" (leave empty or add URL)
```

**Deluxe Room:**
```
type: "Deluxe"  
capacity: 3
price: 2500
status: "available"
description: "Spacious room with premium amenities and city view"
imageUrl: ""
```

**Suite:**
```
type: "Suite"
capacity: 4
price: 4000
status: "available"
description: "Luxurious suite with separate living area"
imageUrl: ""
```

### 2️⃣ Setup Google Apps Script (5 minutes)

1. Create Google Sheet: https://sheets.google.com
2. Name it: "Hotel Bookings"
3. Add headers in row 1:
   ```
   Booking ID | Guest Name | Phone | Email | Room Type | Check-in | Check-out | Guests | Status | Created At
   ```
4. Extensions → Apps Script
5. Copy all code from `google_apps_script.js`
6. Replace `YOUR_SHEET_ID` with your actual Sheet ID
   - Get ID from URL: `https://docs.google.com/spreadsheets/d/YOUR_SHEET_ID/edit`
7. Deploy → New deployment → Web app
   - Execute as: **Me**
   - Who has access: **Anyone**
8. Copy the Web App URL

### 3️⃣ Configure Web App URL (30 seconds)

Open: `lib/services/booking_service.dart`

Line 11, replace:
```dart
static const String googleScriptUrl = 'YOUR_GOOGLE_APPS_SCRIPT_WEB_APP_URL';
```

With your actual URL:
```dart
static const String googleScriptUrl = 'https://script.google.com/macros/s/YOUR_SCRIPT_ID/exec';
```

### 4️⃣ Test Google Apps Script (Optional)

In Apps Script editor:
1. Select `testBooking` function
2. Click Run ▶️
3. Check your email
4. Check Google Sheet

If it works, you're good to go!

### 5️⃣ Run the App

```bash
flutter run
```

Select device (press number):
- Android emulator
- iOS simulator  
- Chrome (web)

## 🎯 Test the Complete Flow

1. **Home Page**
   - Select check-in: Tomorrow
   - Select check-out: 2 days later
   - Set guests: 2
   - Click "Search Available Rooms"

2. **Room Selection**
   - See available rooms
   - Click "Select Room" on any room

3. **Booking Form**
   - First Name: Test
   - Last Name: User
   - Phone: 0812345678
   - Email: your-email@example.com
   - Click "Confirm Booking"

4. **Success!**
   - See confirmation page
   - Check your email
   - Check Google Sheet

## 🔥 Firebase Security Rules (Important!)

Go to: Firebase Console → Firestore Database → Rules

Replace with:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /rooms/{roomId} {
      allow read: if true;
      allow write: if false;
    }
    match /bookings/{bookingId} {
      allow read, create: if true;
      allow update, delete: if false;
    }
  }
}
```

Click **Publish**

## 📊 Expected Results

After booking:
- ✅ Firestore has new document in `bookings` collection
- ✅ Google Sheet has new row with booking
- ✅ Email sent to guest
- ✅ Confirmation page shows booking ID

## ⚠️ Common Issues

**Issue: "No rooms available"**
- ✅ Add rooms to Firestore `rooms` collection
- ✅ Ensure `status: "available"`
- ✅ Check dates are not in the past

**Issue: "Failed to send confirmation email"**
- ✅ Check Google Apps Script URL is correct
- ✅ Verify deployment is set to "Anyone"
- ✅ Check Apps Script execution logs

**Issue: Email not received**
- ✅ Check spam folder
- ✅ Verify email address in form
- ✅ Check Google Apps Script logs

**Issue: Firebase permission denied**
- ✅ Update Firestore security rules (see above)
- ✅ Publish the rules

## 🎨 Customization

### Change Hotel Name
1. `lib/main.dart` - Line 18
2. `lib/pages/home_page.dart` - Line 148  
3. `google_apps_script.js` - Email template

### Change Colors
`lib/main.dart` - Line 23:
```dart
primaryColor: const Color(0xFF1E88E5), // Blue
```

Try:
- Green: `0xFF4CAF50`
- Purple: `0xFF9C27B0`
- Orange: `0xFFFF9800`

### Add Room Images
1. Upload images to Firebase Storage
2. Get download URLs
3. Add URLs to room documents: `imageUrl: "https://..."`

## 📱 Build for Production

### Android APK
```bash
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

### iOS (requires Mac)
```bash
flutter build ios --release
```

## 🎓 Learn More

- Full Documentation: `SETUP_GUIDE.md`
- Project Overview: `PROJECT_SUMMARY.md`
- Google Script: `google_apps_script.js`

## 💡 Tips

1. **Test with real dates** - Use tomorrow for check-in
2. **Check Firestore** after each booking
3. **Monitor Apps Script logs** for debugging
4. **Save booking IDs** for reference
5. **Backup your Google Sheet** regularly

## ✅ You're Ready!

Your hotel booking app is fully functional and ready to use!

**Need help?** Check the detailed guides:
- `SETUP_GUIDE.md` - Complete setup instructions
- `PROJECT_SUMMARY.md` - Project overview
- Firebase Console - For database issues
- Apps Script Editor - For email issues

**Happy booking! 🏨**
