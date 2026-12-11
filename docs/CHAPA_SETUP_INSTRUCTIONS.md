# Chapa Payment Gateway Setup Instructions

## Step 1: Create a Chapa Account

1. Go to https://dashboard.chapa.co
2. Sign up for a free account
3. Verify your email
4. Complete your business profile

## Step 2: Get Your API Keys

1. Log in to your Chapa Dashboard
2. Go to **Settings** → **API Keys**
3. You will see two keys:
   - **Test Secret Key** (starts with `CHASECK_TEST-`)
   - **Live Secret Key** (starts with `CHASECK-`)

## Step 3: Add Your API Keys to the App

Open the file `lib/core/services/chapa_service.dart` and replace the placeholder keys:

```dart
// Replace these with your actual keys from Chapa Dashboard
static const String _testSecretKey = 'CHASECK_TEST-your-actual-test-key-here';
static const String _liveSecretKey = 'CHASECK-your-actual-live-key-here';
```

**IMPORTANT:**

- Use **Test Key** during development
- Use **Live Key** only in production
- Never commit your live keys to Git!

## Step 4: Test the Integration

1. Run your app
2. Add items to cart
3. Go to checkout
4. Select "Chapa" as payment method
5. Click "Pay with Chapa"
6. You'll be redirected to Chapa checkout page
7. Use test payment methods:
   - **Test Telebirr**: Use any phone number
   - **Test Card**: 4200000000000000 (any future expiry, any CVV)

## Step 5: Verify Payment

After completing payment on Chapa:

1. Click "Verify Payment" button in the app
2. The app will check with Chapa if payment was successful
3. If successful, the order will be created

## Supported Payment Methods

- ✅ Telebirr
- ✅ CBE Birr
- ✅ Ebirr
- ✅ Credit/Debit Cards (Visa, Mastercard)
- ✅ Mobile Money

## Transaction Fees

- 2.5% per successful transaction
- No setup fees
- No monthly fees

## Webhook Setup (Advanced - Optional)

For automatic payment verification:

1. Go to Chapa Dashboard → **Settings** → **Webhooks**
2. Add your webhook URL: `https://yourapp.com/api/chapa/webhook`
3. Implement webhook handler in your backend
4. Verify payment signatures for security

## Security Best Practices

1. **Never expose your secret keys** in client-side code
2. Use environment variables for production
3. Implement webhook verification
4. Log all transactions
5. Handle payment failures gracefully

## Troubleshooting

### Payment initialization fails

- Check if API key is correct
- Ensure you're using the right key (test vs live)
- Check Chapa dashboard for error logs

### Payment verification fails

- Wait a few seconds after payment
- Check Chapa dashboard for transaction status
- Ensure transaction reference is correct

### Checkout page doesn't open

- Check internet connection
- Verify browser permissions
- Try different browser

## Support

- Chapa Documentation: https://developer.chapa.co
- Chapa Support: support@chapa.co
- Dashboard: https://dashboard.chapa.co

## Next Steps

1. Test thoroughly with test keys
2. Apply for live account verification
3. Switch to live keys when approved
4. Monitor transactions in Chapa dashboard
5. Set up automatic reconciliation

---

**Need Help?** Contact Chapa support or check their documentation at https://developer.chapa.co
