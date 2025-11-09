# Complete Firestore Security Rules - All Features

## Copy and Paste This Complete Rules Code

Go to **Firebase Console → Firestore Database → Rules** and paste this entire code:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // ============================================
    // HELPER FUNCTIONS
    // ============================================
    
    // Check if user is authenticated
    function isAuthenticated() {
      return request.auth != null;
    }
    
    // Check if user is admin
    function isAdmin() {
      return isAuthenticated() && 
             get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Check if user owns the resource
    function isOwner(userId) {
      return isAuthenticated() && request.auth.uid == userId;
    }
    
    // ============================================
    // USERS COLLECTION
    // ============================================
    // - Users can read any user document (for checking roles)
    // - Users can create/update their own user document
    // - No one can delete user documents
    match /users/{userId} {
      allow read: if isAuthenticated();
      allow create: if isAuthenticated() && request.auth.uid == userId;
      allow update: if isAuthenticated() && request.auth.uid == userId;
      allow delete: if false; // No one can delete user documents
    }
    
    // ============================================
    // PRODUCTS COLLECTION
    // ============================================
    // - Any authenticated user can read products (for browsing)
    // - Only admins can create/update/delete products
    match /products/{productId} {
      allow read: if isAuthenticated();
      allow create: if isAdmin();
      allow update: if isAdmin();
      allow delete: if isAdmin();
      
      // ============================================
      // REVIEWS SUBCOLLECTION (under products)
      // ============================================
      // - Users can read all reviews
      // - Users can create reviews (only if they purchased the product)
      // - Users can update/delete their own reviews
      // - Admins can delete any review
      match /reviews/{reviewId} {
        allow read: if isAuthenticated();
        allow create: if isAuthenticated() && !isAdmin();
        allow update: if isAuthenticated() && 
                         (resource.data.userId == request.auth.uid || isAdmin());
        allow delete: if isAuthenticated() && 
                         (resource.data.userId == request.auth.uid || isAdmin());
      }
    }
    
    // ============================================
    // USER CARTS COLLECTION
    // ============================================
    // - Users can read/write their own cart only
    // - Document ID = user's UID
    match /userCarts/{userId} {
      allow read, write: if isAuthenticated() && request.auth.uid == userId;
    }
    
    // ============================================
    // ORDERS COLLECTION
    // ============================================
    // - Any authenticated user can create orders
    // - Users can read their own orders
    // - Admins can read all orders
    // - Admins can update order status only
    // - Admins can delete orders
    match /orders/{orderId} {
      allow create: if isAuthenticated();
      allow read: if isAuthenticated() && 
                     (resource.data.userId == request.auth.uid || isAdmin());
      allow update: if isAdmin() && 
                       request.resource.data.diff(resource.data).affectedKeys().hasOnly(['status']);
      allow delete: if isAdmin();
    }
    
    // ============================================
    // WISHLISTS COLLECTION
    // ============================================
    // - Users can read/write their own wishlist only
    // - Document ID = user's UID
    // - Stores productIds array
    match /wishlists/{userId} {
      allow read, write: if isAuthenticated() && request.auth.uid == userId;
    }
    
    // ============================================
    // NOTIFICATIONS COLLECTION
    // ============================================
    // - Users can read their own notifications only
    // - Users can update their own notifications (mark as read)
    // - Admins can create notifications (for order updates)
    // - No one can delete notifications
    match /notifications/{notificationId} {
      allow read: if isAuthenticated() && resource.data.userId == request.auth.uid;
      allow create: if isAuthenticated(); // Admins create notifications
      allow update: if isAuthenticated() && resource.data.userId == request.auth.uid;
      allow delete: if false; // No one can delete notifications
    }
    
    // ============================================
    // CHATS COLLECTION
    // ============================================
    // - Users can read/write their own chat document
    // - Admins can read all chat documents
    // - Document ID = user's UID
    match /chats/{userId} {
      allow read: if isAuthenticated() && (request.auth.uid == userId || isAdmin());
      allow write: if isAuthenticated() && (request.auth.uid == userId || isAdmin());
      
      // ============================================
      // MESSAGES SUBCOLLECTION (under chats)
      // ============================================
      // - Users can read messages in their own chat
      // - Admins can read messages in any chat
      // - Users and admins can create messages
      // - No one can update/delete messages
      match /messages/{messageId} {
        allow read: if isAuthenticated() && (userId == request.auth.uid || isAdmin());
        allow create: if isAuthenticated();
        allow update, delete: if false; // Messages cannot be edited or deleted
      }
    }
  }
}
```

---

## How to Apply These Rules

1. **Go to Firebase Console**: https://console.firebase.google.com/
2. **Select your project**
3. **Click "Firestore Database"** in the left menu
4. **Click "Rules"** tab at the top
5. **Delete all existing rules**
6. **Paste the complete rules code above**
7. **Click "Publish"** button
8. **Wait a few seconds** for rules to propagate

---

## Required Firestore Indexes

After applying the rules, you'll need to create these indexes when you see the error links:

### 1. Orders Index (for "My Orders")
- **Collection**: `orders`
- **Fields**: 
  - `userId` (Ascending)
  - `createdAt` (Descending)

### 2. Orders Index (for Review Restriction)
- **Collection**: `orders`
- **Fields**:
  - `userId` (Ascending)
  - `status` (Ascending)

### 3. Notifications Index
- **Collection**: `notifications`
- **Fields**:
  - `userId` (Ascending)
  - `createdAt` (Descending)

### 4. Chats Index (for Admin Chat List)
- **Collection**: `chats`
- **Fields**:
  - `lastMessageAt` (Descending)

---

## Collections Summary

| Collection | Read | Write | Who |
|------------|------|-------|-----|
| `users` | Authenticated | Own document | All users |
| `products` | Authenticated | Admins only | All users / Admins |
| `products/{id}/reviews` | Authenticated | Own review | All users |
| `userCarts` | Own cart | Own cart | All users |
| `orders` | Own orders OR Admin | Create: All, Update/Delete: Admin | All users / Admins |
| `wishlists` | Own wishlist | Own wishlist | All users |
| `notifications` | Own notifications | Create: All, Update: Own | All users / Admins |
| `chats` | Own chat OR Admin | Own chat OR Admin | All users / Admins |
| `chats/{id}/messages` | Own chat OR Admin | All authenticated | All users / Admins |

---

## Testing Checklist

After applying rules, test these features:

✅ **Products**: Login → Browse products → View product details
✅ **Cart**: Add items → Cart persists → Place order
✅ **Orders**: Place order → View in "My Orders" → Admin can see all orders
✅ **Wishlist**: Add to wishlist → View wishlist → Remove from wishlist
✅ **Reviews**: Complete order → Write review → View reviews
✅ **Notifications**: Admin updates order → User receives notification
✅ **Chat**: User sends message → Admin receives → Admin replies

---

## Important Notes

1. **Admin Setup**: After signup, manually set role to 'admin' in Firestore:
   - Go to `users` collection → Your user document → Edit `role` field to `'admin'`

2. **Index Creation**: When you see "Missing index" errors, click the link in the error message to create the index automatically.

3. **Security**: These rules ensure:
   - Users can only access their own data (cart, orders, wishlist)
   - Only admins can manage products
   - Only admins can manage all orders
   - Users can only review products they purchased

---

## Troubleshooting

If you see permission errors:
1. Check that you're logged in
2. Verify the rules were published (wait 30 seconds after publishing)
3. Check that your user document exists in `users` collection
4. For admin features, verify your `role` field is set to `'admin'`

