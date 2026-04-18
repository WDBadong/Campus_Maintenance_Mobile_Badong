# Android Google Sign-In Fix (No SHA-1 Required)

## The Issue
Google Sign-In on Android emulator needs proper configuration. Since you don't have Android SDK/Java setup, here's a testing solution.

## Solution: Use Android Debug Keystore

### Step 1: Get Debug Keystore SHA-1
Run this command in your project directory:
```bash
keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
```

If that doesn't work, try this alternative:
```bash
openssl sha1 -binary "c:\Users\heyit\.android\debug.keystore" | openssl base64
```

### Step 2: Add SHA-1 to Firebase Console
1. Go to: https://console.firebase.google.com
2. Select project: "campusmaintenance-f1b6e"
3. Go to: Project Settings (gear icon) 
4. Scroll down to: "Your apps"
5. Click on your Android app
6. Click: "Add fingerprint"
7. Paste the SHA-1 you got from step 1
8. Click: "Save"

### Step 3: Alternative - Test Without SHA-1
If SHA-1 doesn't work, temporarily disable Google Sign-In and test Email/Password:

In `lib/screens/login_screen.dart`, temporarily comment out Google button:
```dart
/*
ElevatedButton.icon(
  onPressed: _handleGoogleSignIn,
  icon: const Icon(Icons.mail),
  label: const Text('Sign in with Google (ADDU)'),
  style: ElevatedButton.styleFrom(
    minimumSize: const Size(double.infinity, 50),
  ),
),
*/
```

### Step 4: Test Email/Password First
1. In Firebase Console: Authentication -> Sign-in method
2. Enable "Email/Password" provider
3. Test email sign-in to verify Firebase setup works
4. Then come back to Google Sign-In

### Step 5: Final Google Sign-In Setup
Once Email/Password works, enable Google again with proper SHA-1.

## Expected Results
- Email/Password should work immediately
- Google Sign-In will work after SHA-1 is added
- Both will save users to Firestore database

## For Real Android Phones
When testing on real phones (not emulator), Google Sign-In usually works better because phones have Google Play Services properly configured.

Try the Email/Password approach first to confirm your Firebase setup is working!
