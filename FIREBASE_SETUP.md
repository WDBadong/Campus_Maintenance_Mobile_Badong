# Firebase Setup Guide

## Step 1: Firebase Console Setup

1. Go to https://console.firebase.google.com
2. Select your project: "campusmaintenance-f1b6e"
3. Enable Authentication:
   - Go to "Authentication" → "Sign-in method"
   - Enable "Google" provider
   - Enable "Email/Password" provider
   - For Google: Add your app's SHA-1 fingerprint (get it with: `keytool -list -v -keystore ~/.android/debug.keystore`)

## Step 2: Setup Firestore Database

1. In Firebase Console, go to "Firestore Database"
2. Click "Create database"
3. Choose "Start in test mode" (allows read/write for 30 days)
4. Select a location (choose closest to you)

## Step 3: Security Rules

In Firestore → Rules, set these rules:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

## Step 4: Test Your App

1. Run `flutter run` on emulator or device
2. Try Google Sign-In with any @addu.edu.ph email
3. Try Email/Password sign-in
4. Check Firestore Database to see saved users

## Common Issues & Solutions

### Issue: "Google Sign-In failed"
- Make sure Google provider is enabled in Firebase Console
- Check your SHA-1 fingerprint is added
- Ensure google-services.json is correct

### Issue: "Email sign in failed"
- Enable Email/Password provider in Firebase Console
- Check network connection

### Issue: "Database permissions denied"
- Update Firestore security rules
- Make sure you're in test mode initially

## Database Structure

Users will be saved in Firestore like this:
```
users/
  [user-uid]/
    email: "user@addu.edu.ph"
    displayName: "User Name"
    role: "viewer"
    createdAt: "2026-04-07T..."
    lastLoginAt: "2026-04-07T..."
```
