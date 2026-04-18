# Step-by-Step Firebase Setup Guide

## Step 1: Test Firebase Connection First

1. Run this simple test to verify Firebase is connected:
   ```bash
   flutter run test_firebase.dart
   ```

2. If you see "Firebase connected successfully!", your Firebase setup is working
3. If you see error, your google-services.json is wrong

## Step 2: Enable Email/Password Provider

1. Go to: https://console.firebase.google.com
2. Select project: "campusmaintenance-f1b6e"
3. Authentication → Sign-in method
4. Click "Email/Password" → "Enable"

## Step 3: Test Email/Password Sign-In

1. Run your main app: `flutter run -d emulator-5554`
2. Click "Sign in with Email" button
3. Enter any email and password
4. Should create user in Firebase Firestore

## Step 4: Fix Google Sign-In

Once Email/Password works, we know Firebase is connected. Then:
1. Get SHA-1 fingerprint
2. Add to Firebase Console
3. Test Google Sign-In

## Expected Results

### Firebase Test Should Show:
```
✅ Firebase connected successfully!
Project ID: campusmaintenance-f1b6e
```

### Email/Password Should Show:
- User created in Firestore
- Navigate to home screen

### Console Should Show:
- "Starting Google Sign-In..."
- "Google user email: your@email.com"
- "Got access token: true"
- "Firebase user created: [uid]"
- "Sign-in successful"

## Troubleshooting

If Firebase test fails:
- Check google-services.json file exists and is correct
- Verify Firebase project ID matches
- Check internet connection

If Email/Password fails:
- Make sure Email/Password provider is enabled
- Check Firestore security rules

Let's start with this basic test first!
