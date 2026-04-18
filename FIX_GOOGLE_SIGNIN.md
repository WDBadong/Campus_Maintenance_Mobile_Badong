# Fix Google Sign-In API Exception 10

## The Problem
Error: `PlatformException(sign_in_failed, com.google.android.gms.common.api.ApiException: 10: , null, null)`

This means Google Sign-In configuration is incomplete.

## Solution: Enable Google Provider in Firebase Console

### Step 1: Go to Firebase Console
1. Visit: https://console.firebase.google.com
2. Select project: "campusmaintenance-f1b6e"
3. Go to: **Authentication** → **Sign-in method**

### Step 2: Enable Google Provider
1. Click **"Google"**
2. Click **"Enable"**
3. Fill in:
   - **Project public-facing name**: "Campus Maintenance App"
   - **Project support email**: your-email@gmail.com
4. Click **"Save"**

### Step 3: Get OAuth Credentials
1. In the Google provider section, click the **Web SDK configuration** (for testing)
2. Copy the **Client ID** (starts with "xxxxx.apps.googleusercontent.com")

### Step 4: Update Google Sign-In Configuration
Since you have SHA-1 issues, use Web SDK:

In `lib/services/auth_service.dart`, update the GoogleSignIn initialization:

```dart
final GoogleSignIn _googleSignIn = GoogleSignIn(
  clientId: 'YOUR_WEB_CLIENT_ID.apps.googleusercontent.com',
  // Remove host parameter for testing
);
```

### Step 5: Test Again
1. Run: `flutter run -d emulator-5554`
2. Try Google Sign-In
3. Should work now!

## Alternative Quick Fix
If still doesn't work, temporarily remove ADDU restriction:

```dart
// Comment out this block temporarily:
/*
if (!googleUser.email.endsWith('@addu.edu.ph')) {
  print('Email rejected: ${googleUser.email} (not ADDU domain)');
  await _googleSignIn.signOut();
  throw Exception('Only ADDU email (@addu.edu.ph) is allowed');
}
*/
```

This will isolate if the issue is domain restriction or Google configuration.

## Expected Result
After proper setup, you should see:
- "Starting Google Sign-In..."
- "Google user email: your@email.com"
- "Got access token: true"
- "Got id token: true"
- "Firebase user created: [uid]"
- "User saved to database"
- "Sign-in successful"

Try this and let me know the exact error message!
