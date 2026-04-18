# Get Web Client ID for Google Sign-In

## Step 1: Go to Firebase Console
1. Visit: https://console.firebase.google.com
2. Select project: "campusmaintenance-f1b6e"
3. Go to: **Authentication** (left menu)
4. Click: **Sign-in method** (tab)

## Step 2: Configure Google Provider
1. Click on **Google** provider
2. Click **"Web SDK configuration"** (not Android)
3. You'll see:
   - **Web client ID**: `123456789-abc.apps.googleusercontent.com`
   - **Web client secret**: (not needed for our app)

## Step 3: Copy the Web Client ID
Copy the **Web client ID** (looks like: `123456789-abc.apps.googleusercontent.com`)

## Step 4: Update Your Code
In `lib/services/auth_service.dart`, replace line 10:

```dart
// Change this:
clientId: 'your-web-client-id-here.apps.googleusercontent.com',

// To this (with your actual client ID):
clientId: '123456789-abc.apps.googleusercontent.com',
```

## Step 5: Test Again
1. Run: `flutter run -d emulator-5554`
2. Try Google Sign-In
3. Should work now!

## Why This Works
- Web SDK doesn't require SHA-1 fingerprint
- Works for testing on emulator
- Uses OAuth 2.0 flow instead of Android-specific flow

## Expected Console Output
After fixing, you should see:
- "Starting Google Sign-In..."
- "Google user email: your@addu.edu.ph"
- "Got access token: true"
- "Got id token: true"
- "Firebase user created: [uid]"
- "Sign-in successful"

Try this and let me know what happens!
