# PharmaPOS Backend Server

Node.js backend server for handling Chapa payment integration.

## Quick Start

### Windows Users

Double-click `start-backend.bat` - it will:

- Check if Node.js is installed
- Install dependencies if needed
- Start the server

### Manual Start

```bash
# First time only - Install dependencies
npm install

# Start server
npm start

# Or with auto-restart on changes (development)
npm run dev
```

## Prerequisites

- Node.js (v16 or higher)
- npm or yarn

## Installation

1. Navigate to the backend folder:

```bash
cd backend
```

2. Install dependencies:

```bash
npm install
```

## Configuration

The `.env` file is already configured with your Chapa test key. You can modify it if needed:

```env
CHAPA_TEST_SECRET_KEY=CHASECK_TEST-your-test-key-here
PORT=3000
FRONTEND_URL=http://localhost:8080
APP_API_KEY=your-app-api-key
CHAPA_WEBHOOK_SECRET=your-chapa-webhook-secret
ADMIN_API_KEY=your-admin-key
```

## Running the Server

### Development Mode (with auto-restart):

```bash
npm run dev
```

### Production Mode:

```bash
npm start
```

The server will start on http://localhost:3000

## Testing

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

### Test with curl:

```bash
curl -X POST http://localhost:3000/api/chapa/initialize \
  -H "Content-Type: application/json" \
  -d '{
    "amount": 100,
    "currency": "ETB",
    "email": "test@example.com",
    "firstName": "Test",
    "lastName": "User",
    "txRef": "tx_123456"
  }'
```

## API Endpoints

### 1. Health Check

```
GET http://localhost:3000/
```

### 2. Initialize Payment

```
POST http://localhost:3000/api/chapa/initialize
Content-Type: application/json

{
  "amount": 100.50,
  "currency": "ETB",
  "email": "customer@example.com",
  "firstName": "John",
  "lastName": "Doe",
  "txRef": "tx_1234567890",
  "phoneNumber": "+251911234567"
}
```

**Response:**

```json
{
  "success": true,
  "data": {
    "checkout_url": "https://checkout.chapa.co/checkout/...",
    "tx_ref": "tx_1234567890"
  },
  "message": "Hosted Link"
}
```

### 3. Verify Payment

```
GET http://localhost:3000/api/chapa/verify/tx_1234567890
```

**Response:**

```json
{
  "success": true,
  "verified": true,
  "data": {
    "status": "success",
    "amount": 100.5,
    "currency": "ETB",
    "tx_ref": "tx_1234567890"
  }
}
```

### 4. Webhook (Chapa calls this)

```
POST http://localhost:3000/api/chapa/webhook
```

### 5. Get Transaction Status

```
GET http://localhost:3000/api/transactions/tx_1234567890
```

### 6. List All Transactions

```
GET http://localhost:3000/api/transactions
```

## Deployment

### Required environment variables (production)

| Variable | Purpose |
|---|---|
| `NODE_ENV` | Set to `production` |
| `CHAPA_LIVE_SECRET_KEY` | Live Chapa secret key |
| `APP_API_KEY` | Shared secret the Flutter app sends as `x-app-key` header. **Required** — payment endpoints reject requests without it. |
| `CHAPA_WEBHOOK_SECRET` | Secret Chapa sends as `x-chapa-signature` on webhooks |
| `ADMIN_API_KEY` | Protects `/api/transactions*` debug endpoints (`x-admin-key` header) |
| `FRONTEND_URL` | Your deployed web app URL (CORS) |
| `CALLBACK_URL` / `RETURN_URL` | Must point at your deployed backend/frontend |

### Building the Flutter app against this backend

The app reads the backend URL and app key at **compile time** via `--dart-define`:

```bash
flutter build windows --dart-define=BACKEND_URL=https://api.yourdomain.com --dart-define=APP_API_KEY=<same-as-backend>
flutter build apk --dart-define=BACKEND_URL=https://api.yourdomain.com --dart-define=APP_API_KEY=<same-as-backend>
```

Without these flags the app defaults to `http://localhost:3000` (dev only).

See the main `CHAPA_INTEGRATION_GUIDE.md` in the project root for deployment instructions.

### Quick Deploy Options:

- **Heroku**: Free tier available
- **Railway.app**: Recommended, easy setup
- **DigitalOcean**: App Platform

## Troubleshooting

### Port already in use:

```bash
# Find process using port 3000
netstat -ano | findstr :3000

# Kill the process
taskkill /PID <process_id> /F

# Or change port in .env
PORT=3001
```

### CORS errors:

Update `FRONTEND_URL` in `.env` to match your Flutter app's URL

### Chapa API errors:

Check that your API key is correct and active

## Security Notes

⚠️ **Important:**

- Never commit `.env` file to Git (already in .gitignore)
- Use environment variables in production
- Implement rate limiting for production
- Add request validation
- Set up HTTPS/SSL
- Verify webhook signatures

## Logs

The server logs all payment operations:

- 🔵 Blue: Processing
- ✅ Green: Success
- ❌ Red: Error
- 🔔 Bell: Webhook received

## Support

For issues, check:

- Server logs in console
- Chapa Dashboard: https://dashboard.chapa.co
- Chapa Documentation: https://developer.chapa.co

## Complete Guide

For a complete integration guide, see `CHAPA_INTEGRATION_GUIDE.md` in the project root.
