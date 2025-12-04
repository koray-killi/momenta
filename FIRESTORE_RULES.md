# Firestore Security Rules Setup

## Problem
Posts cannot be created because Firestore security rules are not configured.

## Solution
Go to Firebase Console and update Firestore security rules:

### Steps:
1. Go to https://console.firebase.google.com/
2. Select your project: **momenta2**
3. Click on **Firestore Database** in the left menu
4. Click on the **Rules** tab
5. Replace the existing rules with:

```javascript
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    
    // Helper function to check if user is authenticated
    function isSignedIn() {
      return request.auth != null;
    }
    
    // Helper function to check if user owns the document
    function isOwner(userId) {
      return isSignedIn() && request.auth.uid == userId;
    }
    
    // Posts collection rules
    match /posts/{postId} {
      // Anyone authenticated can read posts
      allow read: if isSignedIn();
      
      // Only authenticated users can create posts
      // Must include userId field matching their auth.uid
      allow create: if isSignedIn() 
                    && request.resource.data.userId == request.auth.uid;
      
      // Only post owner can update or delete
      allow update, delete: if isOwner(resource.data.userId);
      
      // Comments subcollection
      match /comments/{commentId} {
        // Anyone authenticated can read comments
        allow read: if isSignedIn();
        
        // Only authenticated users can create comments
        allow create: if isSignedIn()
                      && request.resource.data.userId == request.auth.uid;
        
        // Only comment owner can delete
        allow delete: if isOwner(resource.data.userId);
      }
    }
    
    // User profiles (optional for future use)
    match /users/{userId} {
      allow read: if isSignedIn();
      allow write: if isOwner(userId);
    }
    
    // Habits collection (optional for future use)
    match /habits/{habitId} {
      allow read, write: if isOwner(resource.data.userId);
    }
  }
}
```

6. Click **Publish** button

## Test Mode (Quick Fix for Development)
If you want to test quickly, you can use test mode rules (NOT RECOMMENDED FOR PRODUCTION):

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

This allows any authenticated user to read/write any document.

## After Setting Rules
1. Save and publish the rules in Firebase Console
2. Restart your Flutter app
3. Try creating a post again

## Troubleshooting
If posts still don't work:
1. Check Flutter console for error messages
2. Verify you are signed in (check Profile tab shows your Google info)
3. Check Firebase Console -> Firestore Database -> Data tab to see if posts collection exists
4. Check Firebase Console -> Authentication to verify your user is listed
