# Getting Started with Chapa Payment

## 🎯 What We've Done

You now have a **complete Chapa payment integration** for your PharmaPOS app! Here's what's been set up:

### ✅ Backend Server (Node.js)

- **Location**: `backend/` folder
- Handles all Chapa API calls securely
- Configured with your test API key
- Ready to start with one command

### ✅ Flutter App Updates

- **Chapa Service** (`lib/core/services/chapa_service.dart`)
  - Calls backend instead of Chapa API directly
  - Includes health check for backend
  - Full error handling

- **Checkout Dialog** (`lib/feature/customer/presentation/widgets/checkout_dialog.dart`)
  - Real payment flow (no more simulation!)
  - Opens Chapa page in browser
  - Verifies payment after completion
  - Beautiful error messages

### ✅ Documentation

- `CHAPA_INTEGRATION_GUIDE.md` - Complete integration guide
- `backend/README.md` - Backend API reference
- `backend/start-backend.bat` - Windows quick start script

---

## 🚀 Quick Start (5 Minutes)

### Step 1: Start Backend Server

**Option A - Windows Easy Way:**

1. Open File Explorer
2. Navigate to `backend` folder
3. Double-click `start-backend.bat`
4. Wait for "Server running" message

**Option B - Command Line:**

```bash
cd backend
npm install
npm start
```

You should see:

```
🚀 PharmaPOS Backend Server running on port 3000
```

### Step 2: Run Flutter App

Open a **new terminal** (keep backend running):

```bash
# For web
flutter run -d chrome

# For Windows
flutter run -d windows
```

### Step 3: Test Payment

1. **Login** as customer: `customer2@test.com`
2. **Add products** to cart
3. **Click cart icon** (top right)
4. **Click "Checkout"**
5. **Select "Chapa"** payment method
6. **Click "Proceed"**
7. **Complete payment** in Chapa page (opens in browser)
8. **Click "I Completed Payment"**
9. **Done!** ✅ Order created

---

## 💳 Test Cards

Use these test cards in the Chapa payment page:

### Success Card:

- **Card Number**: `4200 0000 0000 0000`
- **Expiry**: Any future date (e.g., `12/25`)
- **CVV**: Any 3 digits (e.g., `123`)

---

## 🔧 Troubleshooting

### "Backend Not Running" Error

**Problem**: You see an orange warning dialog

**Solution**:

1. Make sure you started the backend (Step 1 above)
2. Check terminal shows "Server running on port 3000"
3. Try opening http://localhost:3000 in browser
4. If shows `{"status":"running"}` → backend is working!

### Backend Won't Start

**Problem**: `npm install` or `npm start` fails

**Solution**:

```bash
# Check Node.js is installed
node --version
npm --version

# If not installed, download from:
# https://nodejs.org/

# Try clearing cache
npm cache clean --force
npm install
```

### Port 3000 Already in Use

**Problem**: Error says port 3000 is already taken

**Solution**:

```bash
# Find what's using port 3000
netstat -ano | findstr :3000

# Kill that process (replace PID with actual number)
taskkill /PID <PID> /F

# Or change port in backend/.env to 3001
```

### Payment Verification Fails

**Problem**: Payment completes but order isn't created

**Solution**:

1. Check backend terminal for error logs (red text)
2. Make sure you clicked "I Completed Payment" **after** paying
3. Try with a different test card
4. Check Chapa dashboard: https://dashboard.chapa.co

---

## 📊 How It Works

```
┌─────────────┐
│ Flutter App │
│  (Customer) │
└──────┬──────┘
       │ 1. Click "Proceed"
       ▼
┌─────────────────┐
│ Backend Server  │◄─── Keeps secret key safe
│  (localhost:3000)│
└────────┬────────┘
         │ 2. Initialize payment
         ▼
    ┌─────────┐
    │  Chapa  │
    │   API   │
    └────┬────┘
         │ 3. Return checkout URL
         ▼
┌──────────────────┐
│  Chapa Checkout  │◄─── Opens in browser
│   Payment Page   │
└────────┬─────────┘
         │ 4. Customer pays
         │
         ▼
┌─────────────────┐
│ Backend Server  │
│   Verifies      │◄─── 5. App asks to verify
└────────┬────────┘
         │ 6. Confirmed!
         ▼
┌─────────────┐
│ Flutter App │
│ Creates Order│ ✅
└─────────────┘
```

---

## 🌐 Going Live (Production)

When ready for real payments:

### 1. Get Chapa Live API Key

1. Complete KYC on https://dashboard.chapa.co
2. Get your **Live Secret Key**

### 2. Deploy Backend

Choose one:

- **Railway.app** (Recommended) - Easy, free tier
- **Heroku** - Classic, free tier
- **DigitalOcean** - More control

See `CHAPA_INTEGRATION_GUIDE.md` for detailed deployment steps.

### 3. Update Flutter App

In `lib/core/services/chapa_service.dart`:

```dart
static const String _backendUrl = kDebugMode
    ? 'http://localhost:3000'
    : 'https://your-deployed-backend.com';  // ← Add your URL
```

### 4. Update Backend .env

```env
CHAPA_LIVE_SECRET_KEY=CHASECK-your-live-key
NODE_ENV=production
```

### 5. Test Everything

- Test with small amounts first
- Test failed payments
- Test cancelled payments
- Monitor Chapa dashboard

---

## 📝 Files Modified

Here's what changed in your project:

```
pharmacy_pos/
├── lib/
│   ├── core/
│   │   └── services/
│   │       └── chapa_service.dart          ← Updated to use backend
│   └── feature/
│       └── customer/
│           ├── pages/
│           │   └── customer_shop_page.dart ← Pass customer name
│           └── widgets/
│               ├── checkout_dialog.dart    ← Real payment flow
│               └── cart_drawer.dart        ← Pass customer name
│
├── backend/                                ← NEW!
│   ├── server.js                          ← Backend API
│   ├── package.json                       ← Dependencies
│   ├── .env                               ← API keys
│   ├── .gitignore                         ← Security
│   ├── README.md                          ← Backend docs
│   └── start-backend.bat                  ← Quick start
│
├── CHAPA_INTEGRATION_GUIDE.md             ← Full guide
└── GETTING_STARTED_WITH_CHAPA.md          ← This file
```

---

## 🎓 Next Steps

1. ✅ **Test the integration** - Try making test payments
2. ✅ **Try different payment methods** - Cards, Telebirr, etc.
3. ✅ **Test error scenarios** - Cancel payment, use wrong card
4. 📖 **Read the full guide** - `CHAPA_INTEGRATION_GUIDE.md`
5. 🚀 **Deploy backend** - When ready for production
6. 💰 **Get live API keys** - For real payments

---

## 🆘 Need Help?

### Resources

- **Chapa Dashboard**: https://dashboard.chapa.co
- **Chapa Docs**: https://developer.chapa.co
- **Backend API**: http://localhost:3000 (when running)

### Check Logs

- **Backend logs**: Look at terminal where you ran `npm start`
- **Flutter logs**: Look at terminal where you ran `flutter run`
- **Browser console**: Press F12 in Chrome

### Common Issues

- Backend not running → Start it first!
- Port already in use → Kill process or change port
- Payment fails → Check backend logs for errors
- CORS errors → Make sure backend is running

---

## ✨ What's Working

✅ Backend server with Chapa integration
✅ Payment initialization
✅ Chapa checkout page redirect
✅ Payment verification
✅ Order creation after payment
✅ Error handling and user feedback
✅ Beautiful UI with loading states
✅ Test mode ready

---

## 🎉 You're All Set!

Your PharmaPOS app now has a **professional payment integration**!

**Start the backend** → **Run the app** → **Make a test payment** → **See it work!**

For detailed information, see:

- `CHAPA_INTEGRATION_GUIDE.md` - Complete guide
- `backend/README.md` - Backend reference

Good luck! 🚀
