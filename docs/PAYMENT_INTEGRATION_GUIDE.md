# 💳 Payment Gateway Integration Guide

## Current Implementation: Demo Mode ✅

The checkout system is currently in **DEMO MODE** - all payments are simulated but the full workflow is functional.

---

## 🎯 How Payment Currently Works

### Flow Overview

1. Customer clicks "Proceed to Checkout"
2. `CheckoutDialog` displays with 3 payment options
3. Customer selects payment method and enters details (if required)
4. Payment is simulated with 2-second delay
5. Order is created in Firestore with `status: 'paid'`
6. Cart is cleared and success message shown

### Payment Methods Available

#### 1. **Cash on Delivery** ✅ Fully Functional

- No external integration needed
- Order created with `paymentMethod: 'cash'`
- Ready for production use

#### 2. **Stripe (Card Payments)** 🔄 Demo Mode

- Simulates card payment processing
- Test card displayed: `4242 4242 4242 4242`
- Generates fake payment ID: `stripe_1234567890`
- **Ready for real Stripe SDK integration**

#### 3. **PayPal** 🔄 Demo Mode

- Simulates PayPal redirect
- Generates fake payment ID: `paypal_1234567890`
- **Ready for real PayPal SDK integration**

---

## 🔧 Integrating Real Payment Gateways

### Option 1: Stripe Integration

#### Step 1: Add Dependencies

```yaml
# pubspec.yaml
dependencies:
  flutter_stripe: ^10.0.0
```

#### Step 2: Initialize Stripe

```dart
// lib/main.dart
import 'package:flutter_stripe/flutter_stripe.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Stripe
  Stripe.publishableKey = 'pk_test_your_publishable_key';

  await Firebase.initializeApp();
  // ... rest of initialization
}
```

#### Step 3: Update CheckoutDialog

```dart
// lib/feature/customer/presentation/widgets/checkout_dialog.dart

Future<void> _processStripePayment() async {
  try {
    // Create Payment Intent on your backend
    final paymentIntentResponse = await http.post(
      Uri.parse('YOUR_BACKEND_URL/create-payment-intent'),
      body: {'amount': (widget.total * 100).toInt()}, // Amount in cents
    );

    final paymentIntentData = jsonDecode(paymentIntentResponse.body);

    // Confirm payment with Stripe SDK
    await Stripe.instance.confirmPayment(
      paymentIntentClientSecret: paymentIntentData['clientSecret'],
      data: PaymentMethodParams.card(
        paymentMethodData: PaymentMethodData(
          billingDetails: BillingDetails(
            email: widget.customerEmail,
          ),
        ),
      ),
    );

    // Payment successful
    return paymentIntentData['paymentIntentId'];
  } catch (e) {
    throw Exception('Stripe payment failed: $e');
  }
}
```

#### Step 4: Backend Setup (Node.js Example)

```javascript
// server.js
const stripe = require("stripe")("sk_test_your_secret_key");

app.post("/create-payment-intent", async (req, res) => {
  const { amount } = req.body;

  const paymentIntent = await stripe.paymentIntents.create({
    amount: amount,
    currency: "usd",
  });

  res.json({
    clientSecret: paymentIntent.client_secret,
    paymentIntentId: paymentIntent.id,
  });
});
```

---

### Option 2: PayPal Integration

#### Step 1: Add Dependencies

```yaml
# pubspec.yaml
dependencies:
  flutter_paypal_checkout: ^1.0.0
```

#### Step 2: Update CheckoutDialog

```dart
// lib/feature/customer/presentation/widgets/checkout_dialog.dart
import 'package:flutter_paypal_checkout/flutter_paypal_checkout.dart';

Future<void> _processPayPalPayment() async {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (BuildContext context) => PaypalCheckout(
        sandboxMode: true, // Set to false for production
        clientId: "YOUR_PAYPAL_CLIENT_ID",
        secretKey: "YOUR_PAYPAL_SECRET_KEY",
        returnURL: "return.example.com",
        cancelURL: "cancel.example.com",
        transactions: [
          {
            "amount": {
              "total": widget.total.toStringAsFixed(2),
              "currency": "USD",
              "details": {
                "subtotal": widget.total.toStringAsFixed(2),
                "shipping": "0",
                "shipping_discount": 0
              }
            },
            "description": "PharmaPOS Order Payment",
            "item_list": {
              "items": [
                // Map your cart items here
              ],
            }
          }
        ],
        note: "Contact us for any questions on your order.",
        onSuccess: (Map params) async {
          // Payment successful
          final paymentId = params['paymentId'];
          widget.onPaymentSuccess('paypal', paymentId);
        },
        onError: (error) {
          throw Exception('PayPal payment failed: $error');
        },
        onCancel: () {
          throw Exception('Payment cancelled');
        },
      ),
    ),
  );
}
```

---

### Option 3: Other Payment Gateways

#### Razorpay (India)

```yaml
dependencies:
  razorpay_flutter: ^1.3.5
```

#### Flutterwave (Africa)

```yaml
dependencies:
  flutterwave_standard: ^1.0.7
```

#### Square

```yaml
dependencies:
  square_in_app_payments: ^1.7.0
```

---

## 🔐 Security Best Practices

### 1. **Never Store Payment Details**

- Never store credit card numbers, CVV, or full card details
- Use payment gateway tokens instead
- Let Stripe/PayPal handle sensitive data

### 2. **Backend Validation**

- Always verify payment on backend before fulfilling orders
- Don't trust client-side payment confirmations alone
- Use webhook verification

### 3. **HTTPS Only**

- Use HTTPS for all payment-related API calls
- Enable SSL pinning for mobile apps

### 4. **PCI Compliance**

- If handling card data, ensure PCI DSS compliance
- Use payment gateways' pre-built UI components when possible

---

## 📊 Webhook Integration (Recommended)

### Why Webhooks?

- Verify payments server-side
- Handle payment failures gracefully
- Update order status reliably

### Example: Stripe Webhook Handler

```javascript
// server.js
app.post('/webhook', express.raw({type: 'application/json'}), (req, res) => {
  const sig = req.headers['stripe-signature'];

  let event;
  try {
    event = stripe.webhooks.constructEvent(
      req.body,
      sig,
      'whsec_your_webhook_secret'
    );
  } catch (err) {
    return res.status(400).send(`Webhook Error: ${err.message}`);
  }

  // Handle the event
  switch (event.type) {
    case 'payment_intent.succeeded':
      const paymentIntent = event.data.object;
      // Update Firestore order status
      await updateOrderStatus(paymentIntent.id, 'paid');
      break;
    case 'payment_intent.payment_failed':
      // Handle failure
      await updateOrderStatus(paymentIntent.id, 'failed');
      break;
  }

  res.json({received: true});
});
```

---

## 🧪 Testing Payment Integration

### Test Cards

#### Stripe Test Cards

```
Success: 4242 4242 4242 4242
Decline: 4000 0000 0000 0002
3D Secure: 4000 0025 0000 3155
```

#### PayPal Sandbox

- Create test accounts at: https://developer.paypal.com/
- Use sandbox credentials for testing

---

## 📱 Current Code Locations

### Where to Modify for Real Integration

1. **Checkout Dialog**
   - File: `lib/feature/customer/presentation/widgets/checkout_dialog.dart`
   - Method: `_processPayment()` (line ~280)
   - Replace simulation with real payment SDK calls

2. **Order Creation**
   - File: `lib/feature/customer/presentation/cubits/customer_shop_cubit.dart`
   - Method: `createOrder()` (line ~109)
   - Add payment verification before order creation

3. **Backend Integration**
   - Create Cloud Functions or backend API
   - Handle payment intent creation
   - Set up webhooks for payment verification

---

## 💰 Cost Considerations

### Stripe Fees

- 2.9% + $0.30 per successful card charge
- No monthly fees for standard plan

### PayPal Fees

- 2.9% + $0.30 per transaction
- Additional fees for currency conversion

### Razorpay (India)

- 2% per transaction
- No setup fees

---

## 🎯 Implementation Priority

### Phase 1: Basic Integration ⭐

1. Choose primary payment gateway (Stripe recommended)
2. Add SDK and initialize
3. Replace demo payment with real SDK calls
4. Test with sandbox/test mode

### Phase 2: Backend Integration ⭐⭐

1. Create backend API for payment intents
2. Implement webhook handling
3. Add server-side order verification

### Phase 3: Advanced Features ⭐⭐⭐

1. Add multiple payment methods
2. Implement refunds
3. Add payment history for customers
4. Set up automatic reconciliation

---

## 📞 Getting Started Checklist

- [ ] Choose payment gateway (Stripe, PayPal, etc.)
- [ ] Create merchant/developer account
- [ ] Get API keys (publishable + secret)
- [ ] Add Flutter SDK dependency
- [ ] Initialize SDK in main.dart
- [ ] Update checkout_dialog.dart with real SDK calls
- [ ] Set up backend for payment intents (optional but recommended)
- [ ] Configure webhooks
- [ ] Test with sandbox/test cards
- [ ] Update Firestore security rules for orders
- [ ] Deploy and test in production mode

---

## 🆘 Troubleshooting

### "Payment Failed" Error

- Check API keys are correct
- Verify internet connection
- Check Stripe/PayPal dashboard for error details
- Ensure test mode is enabled for testing

### "Order Not Created"

- Check Firestore rules allow order creation
- Verify user is authenticated
- Check console for Firebase errors

### "Payment Succeeded but Order Not Updated"

- Implement webhooks for reliable status updates
- Add retry logic for order updates
- Check backend logs if using Cloud Functions

---

**Ready to integrate real payments?** Start with Stripe - it has excellent Flutter support and comprehensive documentation!

For more help:

- Stripe Docs: https://stripe.com/docs/payments
- PayPal Docs: https://developer.paypal.com/
- Flutter Stripe Package: https://pub.dev/packages/flutter_stripe
