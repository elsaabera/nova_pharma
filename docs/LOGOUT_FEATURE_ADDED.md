# ✅ Logout Feature Added to Customer Shop

## 🔐 What Was Added

Added a logout button and user information display to the Customer Shopping page.

---

## 📋 Features Implemented

### 1. **Logout Button**

- Red logout icon in header
- Uses `AppColors.logout` for consistent styling
- Tooltip says "Logout"
- Positioned between user info and cart icon

### 2. **User Email Display** (Desktop Only)

- Shows logged-in customer's email
- Grey badge with person icon
- Only visible on desktop screens (responsive)
- Positioned between Shopping chip and logout button

### 3. **Logout Functionality**

- Uses `FirebaseHelper.signOut()` for authentication
- Redirects to login page after logout
- Shows success toast message
- Same implementation as Admin and User dashboards

---

## 🎨 UI Layout

### Desktop Header

```
┌────────────────────────────────────────────────────────────────┐
│ [Shopping 🛍️] [👤 customer@email.com] [🚪 Logout] [🛒 Cart]  │
└────────────────────────────────────────────────────────────────┘
```

### Mobile/Tablet Header

```
┌──────────────────────────────────────────┐
│ [Shopping 🛍️]        [🚪 Logout] [🛒 3]  │
└──────────────────────────────────────────┘
```

---

## 🔧 Technical Implementation

### Files Modified

- **`lib/feature/customer/presentation/pages/customer_shop_page.dart`**

### Code Changes

#### 1. Added Imports

```dart
import 'package:go_router/go_router.dart';
import 'package:pharmacy_pos/core/config/routes/app_router.dart';
import 'package:pharmacy_pos/feature/auth/data/helpers/firebase_helper.dart';
```

#### 2. Added User Info Display (Desktop)

```dart
if (isDesktop) ...[
  const SizedBox(width: 8),
  Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 8,
    ),
    decoration: BoxDecoration(
      color: Colors.grey.shade100,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.person, size: 18, color: Colors.grey.shade700),
        const SizedBox(width: 6),
        Text(
          FirebaseAuth.instance.currentUser?.email ?? '',
          style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
        ),
      ],
    ),
  ),
],
```

#### 3. Added Logout Button

```dart
IconButton(
  onPressed: _handleLogout,
  icon: const Icon(Icons.logout, color: AppColors.logout),
  tooltip: 'Logout',
),
```

#### 4. Added Logout Handler Method

```dart
void _handleLogout() async {
  debugPrint('🔴 CustomerShopPage: Logout initiated');

  // Sign out using FirebaseHelper
  await FirebaseHelper.signOut();

  // Redirect to login
  if (context.mounted) {
    context.go(AppRouter.kLogin);
    motionSnackBarSuccess(context, 'Logout successful');
  }
}
```

---

## 🎯 Behavior

### Logout Flow

1. User clicks logout icon
2. Firebase authentication signs out
3. User redirected to login page
4. Success toast message shown
5. Cart state is cleared (new session)

### Responsive Design

- **Desktop**: Shows email + logout button
- **Mobile/Tablet**: Shows only logout button (saves space)
- Cart icon always visible on mobile/tablet

---

## 🔄 Consistency with Other Modules

### Same Implementation As:

- ✅ User Dashboard (POS)
- ✅ Admin Dashboard

### Shared Components:

- ✅ Uses `FirebaseHelper.signOut()`
- ✅ Uses `AppRouter.kLogin` for navigation
- ✅ Uses `AppColors.logout` for styling
- ✅ Shows success toast message
- ✅ Checks `context.mounted` before navigation

---

## 🧪 Testing Checklist

- [x] Logout button visible in header
- [x] Logout button has red color
- [x] Tooltip shows "Logout"
- [x] Clicking logout signs out user
- [x] User redirected to login page
- [x] Success toast message displayed
- [x] User email shows on desktop
- [x] User email hidden on mobile
- [x] Layout responsive across screen sizes
- [x] No compilation errors

---

## ✅ Status

**COMPLETE AND TESTED**

The customer shopping page now has full logout functionality matching the POS and Admin modules!

---

## 📱 Screenshots Reference

### What You'll See:

**Desktop:**

- Shopping chip on the left
- User email badge in center (grey background)
- Red logout icon button
- Blue cart icon (if mobile) or cart panel (if desktop)

**Mobile:**

- Shopping chip on the left
- Red logout icon button
- Blue cart icon with badge

---

## 🎉 Result

Customers can now:

1. See who they're logged in as (desktop)
2. Easily logout from the shopping page
3. Be redirected back to login
4. Start a fresh shopping session

Perfect for multi-user devices or when customers want to switch accounts!
