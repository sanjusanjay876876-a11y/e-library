# Firebase Backend Setup Guide

The app is encounterting errors because some settings in your Firebase Console need to be enabled or adjusted. Follow these steps to fix them.

## 1. Enable Email/Password Authentication
This will fix the `CONFIGURATION_NOT_FOUND` error.

1.  Go to the [Firebase Console](https://console.firebase.google.com/).
2.  Select your project: **library-app-d7bdf**.
3.  In the left sidebar, click on **Authentication**.
4.  Click on the **Sign-in method** tab.
5.  Click **Add new provider**.
6.  Select **Email/Password**.
7.  Enable the **Email/Password** switch (the first one).
8.  Click **Save**.

## 2. Update Firestore Security Rules
This will fix the `PERMISSION_DENIED` errors.

1.  In the Firebase Console left sidebar, click on **Firestore Database**.
2.  Click on the **Rules** tab.
3.  Replace the existing rules with these "development" rules (which allow reading and writing for now):

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow anyone to read/write for development purposes
    // WARNING: Secure these rules before publishing your app!
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

4.  Click **Publish**.

## 3. Verify Project Settings (Optional)
If you still see errors, ensure that your `google-services.json` matches the project and that there are no "App Check" restrictions.

1.  In the Firebase Console, click the **Gear Icon** (Project settings) next to "Project Overview".
2.  Ensure the Android app with package name `com.example.frontend` is listed.
3.  If you changed anything, you might need to re-download `google-services.json` and replace the one in `android/app/`.

---

**After completing these steps, please restart the app by hitting 'R' in the console or re-running the command.**
