# Google Sign-In Debugging Guide

## Common Issues & Solutions

### Issue 1: "Google Sign-In failed" Error

**Possible Causes:**
1. Google provider not enabled in Firebase Console
2. SHA-1 fingerprint not added
3. Wrong OAuth configuration
4. Network issues

**Solutions:**

#### Step 1: Check Firebase Console
1. Go to: https://console.firebase.google.com
2. Select project: "campusmaintenance-f1b6e"
3. Go to: Authentication → Sign-in method
4. Make sure "Google" is **Enabled** (green status)

#### Step 2: Add SHA-1 Fingerprint
Since Android SDK is missing, use this alternative:

1. In Firebase Console → Authentication → Sign-in method → Google
2. Click "Web SDK configuration" (works for testing)
3. Copy the **Web Client ID** and **Client Secret**
4. Update your code temporarily (for testing only):

```dart
// In lib/services/auth_service.dart, temporarily add:
final GoogleSignIn _googleSignIn = GoogleSignIn(
  clientId: 'your-web-client-id-here',
  serverClientId: 'your-web-server-client-id-here',
);
```

#### Step 3: Test with Web Instead
1. Run: `flutter run -d chrome`
2. Try Google Sign-In in browser
3. If it works in browser, the issue is Android-specific

### Issue 2: Email Domain Rejection

**Problem:** "Only ADDU email (@addu.edu.ph) is allowed"

**Solution:** Test with actual ADDU email:
- Use your real @addu.edu.ph email
- Make sure it's a valid ADDU student/staff email

### Issue 3: Debug Mode

**Add these print statements to see exact error:**

I've already added debug prints to your auth service. Now:

1. Run: `flutter run -d chrome` (easier for debugging)
2. Try Google Sign-In
3. Check console output for detailed error messages
4. Look for these specific messages:
   - "Starting Google Sign-In..."
   - "Google user email: your@email.com"
   - "Got access token: true/false"
   - "Google Sign-In error: [exact error]"

### Issue 4: Temporary Fix (Testing Only)

If all else fails, temporarily remove ADDU restriction:

```dart
// In lib/services/auth_service.dart, comment out:
// if (!googleUser.email.endsWith('@addu.edu.ph')) {
//   await _googleSignIn.signOut();
//   throw Exception('Only ADDU email allowed');
// }
```

### Quick Test Steps:

1. **Test Web Version:**
   ```bash
   flutter run -d chrome
   ```

2. **Check Console Logs:**
   - Look for red error messages
   - Note the exact error text

3. **Verify Firebase Setup:**
   - Google provider enabled?
   - Web SDK configured?
   - Test user exists in Firestore?

Run through these steps and tell me what specific error message you see in the console!
