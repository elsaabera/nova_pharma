# 🛒 Customer Portal - PharmaPOS

## Overview

The Customer Portal allows customers to browse available products, add them to cart, and complete purchases using multiple payment methods including credit cards (Stripe), PayPal, and Cash on Delivery.

---

## 🎯 Features

### For Customers:

- ✅ **Browse Products** - View all available medicines with images, prices, and stock info
- ✅ **Search Functionality** - Find products by name or barcode
- ✅ **Shopping Cart** - Add/remove items, adjust quantities
- ✅ **Multiple Payment Methods**:
  - 💳 Credit/Debit Card (Stripe integration ready)
  - 💰 PayPal (integration ready)
  - 💵 Cash on Delivery
- ✅ **Order History** - View past orders
- ✅ **Responsive Design** - Works on mobile, tablet, and desktop

### For Admin:

- ✅ **Create Customer Accounts** - Pre-assign customer role
- ✅ **View Orders** - Track all customer orders
- ✅ **Manage Products** - Control what's available to customers

---

## 🚀 How It Works

### 1. **Customer Registration**

**Option A: Admin Pre-Creates Customer**

```
1. Admin logs in
2. Goes to User Management
3. Adds new user with role "Customer"
4. Customer signs up with that email
5. Automatically gets customer role ✅
```

**Option B: Self Sign-Up**

```
1. User signs up normally
2. Admin changes role to "Customer" in User Management
3. User logs out and logs back in
4. Redirected to Customer Shop ✅
```

### 2. **Customer Shopping Flow**

```
Customer Login
    ↓
Customer Shop Page (Browse Products)
    ↓
Add to Cart
    ↓
View Cart (Desktop sidebar / Mobile drawer)
    ↓
Checkout Button
    ↓
Select Payment Method
    ↓
Enter Payment Details
    ↓
Place Order
    ↓
Order Confirmation ✅
```

---

## 💳 Payment Gateway Integration

### **Current Status: Demo Mode**

The checkout dialog currently works in **demo/test mode**. Here's how to integrate real payment gateways:

### 🔵 **Stripe Integration**

1. **Add Stripe Dependencies**

```yaml
# pubspec.yaml
dependencies:
  flutter_stripe: ^10.0.0
```

2. **Initialize Stripe**

```dart
// lib/main.dart
import 'package:flutter_stripe/flutter_stripe.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Stripe
  Stripe.publishableKey = 'your_publishable_key_here';

  // ... rest of initialization
}
```

3. **Update Checkout Dialog**
   Replace the demo payment processing in `checkout_dialog.dart`:

```dart
// In _processPayment method
case 'stripe':
  // Real Stripe integration
  final paymentIntent = await createPaymentIntent(
    amount: (widget.total * 100).toInt(), // Amount in cents
    currency: 'usd',
  );

  await Stripe.instance.initPaymentSheet(
    paymentSheetParameters: SetupPaymentSheetParameters(
      paymentIntentClientSecret: paymentIntent['client_secret'],
      merchantDisplayName: 'PharmaPOS',
    ),
  );

  await Stripe.instance.presentPaymentSheet();
  paymentId = paymentIntent['id'];
  break;
```

4. **Create Backend Endpoint**
   You need a server endpoint to create payment intents:

```javascript
// Node.js example
const stripe = require("stripe")("your_secret_key");

app.post("/create-payment-intent", async (req, res) => {
  const { amount } = req.body;

  const paymentIntent = await stripe.paymentIntents.create({
    amount: amount,
    currency: "usd",
  });

  res.json({ client_secret: paymentIntent.client_secret });
});
```

### 🔵 **PayPal Integration**

1. **Add PayPal Dependencies**

```yaml
# pubspec.yaml
dependencies:
  flutter_paypal_checkout: ^1.0.0
```

2. **Update Checkout Dialog**

```dart
case 'paypal':
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (BuildContext context) => PaypalCheckout(
        sandboxMode: true, // Set to false for production
        clientId: "your_client_id",
        secretKey: "your_secret_key",
        returnURL: "return.example.com",
        cancelURL: "cancel.example.com",
        transactions: [
          {
            "amount": {
              "total": widget.total.toStringAsFixed(2),
              "currency": "USD",
            },
            "description": "PharmaPOS Order",
          }
        ],
        onSuccess: (Map params) async {
          paymentId = params['paymentId'];
          // Complete order
        },
        onError: (error) {
          // Handle error
        },
        onCancel: () {
          // Handle cancellation
        },
      ),
    ),
  );
  break;
```

---

## 📁 Project Structure

```
lib/feature/customer/
├── data/
│   └── models/
│       └── order_model.dart          # Order data model
├── presentation/
│   ├── cubits/
│   │   ├── customer_shop_cubit.dart  # Business logic
│   │   └── customer_shop_state.dart  # State management
│   ├── pages/
│   │   └── customer_shop_page.dart   # Main shopping page
│   └── widgets/
│       ├── product_card_customer.dart # Product display card
│       ├── cart_drawer.dart          # Mobile cart drawer
│       └── checkout_dialog.dart      # Payment dialog
```

---

## 🔒 Security Best Practices

### **NEVER** store these in your code:

- ❌ Stripe secret keys
- ❌ PayPal secret keys
- ❌ API credentials

### **DO** store them in:

- ✅ Environment variables
- ✅ Backend server
- ✅ Firebase Functions

### Example:

```dart
// ❌ BAD
final stripeKey = 'sk_test_12345...';

// ✅ GOOD
final stripeKey = dotenv.env['STRIPE_SECRET_KEY'];
```

---

## 🗄️ Firestore Structure

### Orders Collection

```
orders/
  ├── ORD-1234567890/
  │   ├── id: "ORD-1234567890"
  │   ├── customerId: "user_uid"
  │   ├── customerEmail: "customer@example.com"
  │   ├── items: [
  │   │   {
  │   │     barcode: "12345",
  │   │     name: "Medicine Name",
  │   │     price: 19.99,
  │   │     quantity: 2,
  │   │     imageUrl: "..."
  │   │   }
  │   ├── ]
  │   ├── total: 39.98
  │   ├── status: "paid" | "pending" | "completed" | "cancelled"
  │   ├── createdAt: "2024-01-01T12:00:00Z"
  │   ├── paymentMethod: "stripe" | "paypal" | "cash"
  │   └── paymentId: "payment_123"
```

---

## 🧪 Testing

### Test Credit Cards (Stripe Test Mode)

| Card Number         | Description             |
| ------------------- | ----------------------- |
| 4242 4242 4242 4242 | Successful payment      |
| 4000 0000 0000 0002 | Card declined           |
| 4000 0025 0000 3155 | Requires authentication |

**Test Details:**

- Expiry: Any future date (e.g., 12/25)
- CVV: Any 3 digits (e.g., 123)
- ZIP: Any 5 digits (e.g., 12345)

### Testing Flow

1. **Create Test Customer**

```
Email: customer@test.com
Role: customer
```

2. **Add Test Products** (as admin)

```
Ensure products have:
- Stock > 0
- Valid images
- Reasonable prices
```

3. **Test Checkout**

```
- Add products to cart
- Proceed to checkout
- Try each payment method
- Verify order creation
```

---

## 🎨 Customization

### Change Theme Colors

```dart
// lib/core/constants/colors.dart
class AppColors {
  static const Color primaryBlue = Color(0xFF2196F3); // Change this
  // ... other colors
}
```

### Modify Product Card Layout

```dart
// lib/feature/customer/presentation/widgets/product_card_customer.dart
// Adjust flex values, padding, etc.
```

### Add More Payment Methods

```dart
// lib/feature/customer/presentation/widgets/checkout_dialog.dart
// Add new payment method tile:
_buildPaymentMethodTile(
  'apple_pay',
  'Apple Pay',
  Icons.apple,
),
```

---

## 📊 Order Management (Future Enhancement)

### For Customers:

- View order history
- Track order status
- Reorder functionality
- Order cancellation

### For Staff/Admin:

- View all orders
- Update order status
- Process refunds
- Generate reports

---

## 🔄 Next Steps

1. **Choose Payment Gateway** (Stripe recommended)
2. **Set up backend** for payment processing
3. **Get API keys** from payment provider
4. **Integrate SDK** using examples above
5. **Test thoroughly** in sandbox mode
6. **Go live** with production keys

---

## 📞 Support

For payment gateway specific issues:

- **Stripe**: https://stripe.com/docs
- **PayPal**: https://developer.paypal.com/

For PharmaPOS issues:

- Check the main README.md
- Review Firestore rules
- Verify user roles

---

## ⚠️ Important Notes

1. **PCI Compliance**: When handling credit cards, ensure PCI compliance
2. **SSL Certificate**: Use HTTPS in production
3. **Testing**: Always test in sandbox/test mode first
4. **Webhooks**: Set up webhooks for payment confirmations
5. **Error Handling**: Implement comprehensive error handling

---

## ✅ Checklist Before Going Live

- [ ] Payment gateway configured
- [ ] Backend endpoints secured
- [ ] SSL certificate installed
- [ ] Test all payment methods
- [ ] Firestore security rules updated
- [ ] Error logging implemented
- [ ] Customer support flow ready
- [ ] Terms & conditions added
- [ ] Privacy policy in place
- [ ] Refund policy defined

---

**Your Customer Portal is ready! 🎉**

Customers can now browse products and place orders with multiple payment options!
