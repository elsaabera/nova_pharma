# Chapa Payment Integration Guide

## Overview

This guide will help you set up and test the Chapa payment gateway integration for PharmaPOS.

## Architecture

The integration uses a **backend-first approach** for security:

```
Flutter App → Backend Server → Chapa API → Payment Page
            ↓ (after payment)
Flutter App ← Backend Server ← Chapa Webhook
```

**Why Backend?**

- Chapa API blocks direct browser calls (CORS security)
- Keeps your secret key secure (not exposed in Flutter app)
- Handles webhooks for payment verification

## Prerequisites

✅ Node.js (v16 or higher) - [Download here](https://nodejs.org/)
✅ npm (comes with Node.js)
✅ Chapa Test Account - [Sign up here](https://dashboard.chapa.co)

## Step 1: Install Node.js

1. Check if Node.js is installed:

```bash
node --version
npm --version
```

2. If not installed, download from: https://nodejs.org/
   - Windows: Download the installer and run it
   - Follow the installation wizard

## Step 2: Setup Backend Server

### Navigate to Backend Folder

```bash
cd backend
```

### Install Dependencies

```bash
npm install
```

This will install:

- `express` - Web server framework
- `cors` - Handle cross-origin requests
- `axios` - HTTP client for Chapa API
- `dotenv` - Environment variable management
- `nodemon` - Auto-restart server on changes (dev only)

### Verify Environment Variables

The `.env` file is already configured with your test key:

```env
CHAPA_TEST_SECRET_KEY=CHASECK_TEST-your-test-key-here
PORT=3000
NODE_ENV=development
FRONTEND_URL=http://localhost:8080
CALLBACK_URL=http://localhost:3000/api/chapa/webhook
RETURN_URL=http://localhost:8080/#/customerShop
```

### Start the Server

**Development Mode (recommended):**

```bash
npm run dev
```

**Or Production Mode:**

```bash
npm start
```

You should see:

```
🚀 PharmaPOS Backend Server running on port 3000
📍 Environment: development
🔑 Using Chapa TEST keys
🌐 Frontend URL: http://localhost:8080
```

### Test Backend Health

Open your browser and go to:

```
http://localhost:3000
```

You should see:

```json
{
  "status": "running",
  "message": "PharmaPOS Backend API",
  "environment": "development"
}
```

## Step 3: Run Flutter App

### Open New Terminal

Keep the backend server running in one terminal, open a new one for Flutter.

### Run Flutter App

```bash
# For web
flutter run -d chrome

# For Windows
flutter run -d windows
```

## Step 4: Test Payment Flow

### 1. Login as Customer

- Email: `customer2@test.com`
- Password: (your password)

### 2. Add Products to Cart

- Browse products
- Click "Add to Cart" on products you want

### 3. Open Cart and Checkout

- Click the cart icon (top right)
- Click "Checkout" button

### 4. Complete Payment

1. **Select Chapa** as payment method
2. Click **"Proceed"** button
3. **App checks backend** - If backend is not running, you'll see a warning
4. **Payment page opens** in your browser
5. **Complete test payment** in Chapa page
6. **Return to app** and click "I Completed Payment"
7. **App verifies payment** with backend
8. **Order is created** ✅

## Step 5: Test Payment Options

### Test with Chapa Test Cards

Chapa provides test cards for testing:

**Test Card (Success):**

- Card Number: `4200 0000 0000 0000`
- Expiry: Any future date (e.g., `12/25`)
- CVV: Any 3 digits (e.g., `123`)

### Test with Telebirr

Use Chapa's test Telebirr credentials (check Chapa dashboard docs)

## Troubleshooting

### Problem: "Backend Not Running" Error

**Solution:**

1. Make sure you're in the `backend` folder
2. Run `npm install` (first time only)
3. Run `npm start` or `npm run dev`
4. Wait for "🚀 PharmaPOS Backend Server running" message
5. Try payment again

### Problem: Port 3000 Already in Use

**Solution:**

```bash
# Windows - Find process using port 3000
netstat -ano | findstr :3000

# Kill the process (replace PID with actual number)
taskkill /PID <PID> /F

# Or change port in backend/.env
PORT=3001
```

Then update Flutter app's backend URL:
`lib/core/services/chapa_service.dart` → Change `3000` to `3001`

### Problem: CORS Errors in Browser Console

**Solution:**

- Make sure backend is running
- Check `FRONTEND_URL` in `backend/.env` matches your Flutter app URL
- Restart backend server after changing `.env`

### Problem: Payment Verification Fails

**Solution:**

1. Check backend logs for errors
2. Verify your Chapa API key is correct
3. Make sure you completed the test payment
4. Try with a different test card

### Problem: npm install fails

**Solution:**

```bash
# Clear npm cache
npm cache clean --force

# Try again
npm install

# If still fails, delete node_modules and try again
rm -rf node_modules
npm install
```

## Backend API Reference

### Initialize Payment

```
POST http://localhost:3000/api/chapa/initialize

{
  "amount": 100.50,
  "currency": "ETB",
  "email": "customer@example.com",
  "firstName": "John",
  "lastName": "Doe",
  "txRef": "tx_1234567890"
}
```

### Verify Payment

```
GET http://localhost:3000/api/chapa/verify/tx_1234567890
```

### Get Transaction

```
GET http://localhost:3000/api/transactions/tx_1234567890
```

### List All Transactions

```
GET http://localhost:3000/api/transactions
```

## Production Deployment

### Option 1: Heroku (Free Tier Available)

```bash
# Install Heroku CLI
# Then:
heroku login
heroku create pharmacypos-backend
git add .
git commit -m "Backend setup"
git push heroku main
heroku config:set CHAPA_TEST_SECRET_KEY=your-key
```

### Option 2: Railway.app (Recommended)

1. Go to https://railway.app
2. Sign in with GitHub
3. Click "New Project" → "Deploy from GitHub repo"
4. Select your repo
5. Add environment variables:
   - `CHAPA_TEST_SECRET_KEY`
   - `NODE_ENV=production`
   - `FRONTEND_URL=your-flutter-app-url`
6. Click "Deploy"
7. Copy the deployed URL

### Option 3: DigitalOcean App Platform

1. Go to https://cloud.digitalocean.com/apps
2. Create new app
3. Connect GitHub
4. Select repo and branch
5. Configure environment variables
6. Deploy

### Update Flutter App with Production URL

In `lib/core/services/chapa_service.dart`:

```dart
static const String _backendUrl = kDebugMode
    ? 'http://localhost:3000'
    : 'https://your-deployed-backend-url.com';  // Update this
```

## Security Checklist

✅ Never commit `.env` file to Git
✅ Use environment variables in production
✅ Enable HTTPS/SSL for production
✅ Implement rate limiting
✅ Add request validation
✅ Verify Chapa webhook signatures
✅ Use Chapa LIVE keys in production (not test keys)

## Going Live with Real Payments

### 1. Get Chapa Live API Keys

1. Complete Chapa KYC verification
2. Go to https://dashboard.chapa.co/settings/api-keys
3. Copy your **Live Secret Key**

### 2. Update Backend Environment

```env
CHAPA_LIVE_SECRET_KEY=CHASECK-your-live-key-here
NODE_ENV=production
```

### 3. Test Thoroughly

⚠️ **Test everything with test keys first!**

- Small payment amounts
- Failed payments
- Cancelled payments
- Network errors

### 4. Monitor Transactions

- Check Chapa dashboard regularly
- Monitor backend logs
- Set up error notifications

## Support

### Chapa Resources

- Dashboard: https://dashboard.chapa.co
- Docs: https://developer.chapa.co
- Support: support@chapa.co

### Backend Server Logs

Watch logs for debugging:

```bash
# In backend folder
npm run dev
```

Look for:

- 🔵 Blue: Processing
- ✅ Green: Success
- ❌ Red: Error
- 🔔 Bell: Webhook

## Next Steps

✅ Test payment flow end-to-end
✅ Try different payment methods (Telebirr, CBE Birr, Cards)
✅ Test error scenarios (cancelled payments, failed payments)
✅ Deploy backend to production
✅ Update Flutter app with production backend URL
✅ Get Chapa live API keys
✅ Go live!

## Questions?

If you encounter any issues:

1. Check backend server logs
2. Check browser console for errors
3. Verify all environment variables
4. Test with curl/Postman to isolate the issue

Good luck! 🚀
