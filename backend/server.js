const express = require('express');
const cors = require('cors');
const axios = require('axios');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

// Allowed Origins for CORS
const allowedOrigins = process.env.ALLOWED_ORIGINS
  ? process.env.ALLOWED_ORIGINS.split(',').map(s => s.trim())
  : ['http://localhost:8080', 'http://localhost:3000', 'http://127.0.0.1:8080'];

if (process.env.FRONTEND_URL && !allowedOrigins.includes(process.env.FRONTEND_URL)) {
  allowedOrigins.push(process.env.FRONTEND_URL);
}

// Middleware
app.use(cors({
  origin: (origin, callback) => {
    // Allow non-browser requests (mobile apps, Postman, server-to-server)
    if (!origin) return callback(null, true);
    if (process.env.NODE_ENV !== 'production' || allowedOrigins.includes(origin)) {
      return callback(null, true);
    }
    return callback(new Error('CORS policy: Request origin not allowed'));
  },
  methods: ['GET', 'POST', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization', 'x-chapa-signature', 'x-admin-key', 'x-app-key'],
  credentials: false
}));

app.use(express.json({ limit: '1mb' }));
app.use(express.urlencoded({ extended: true, limit: '1mb' }));

// Chapa Configuration
const CHAPA_URL = 'https://api.chapa.co/v1';
const CHAPA_SECRET_KEY = process.env.NODE_ENV === 'production' 
  ? process.env.CHAPA_LIVE_SECRET_KEY 
  : process.env.CHAPA_TEST_SECRET_KEY;

// Store for pending transactions (in-memory for dev, use Redis/DB in prod)
const pendingTransactions = new Map();

// Helper middleware: shared app key for client-facing payment endpoints.
// In production the Flutter app must send 'x-app-key' matching APP_API_KEY.
const requireAppKey = (req, res, next) => {
  if (process.env.NODE_ENV !== 'production') {
    return next(); // Allow in local development
  }
  const expected = process.env.APP_API_KEY;
  if (!expected) {
    console.error('❌ APP_API_KEY is not configured - refusing payment requests');
    return res.status(503).json({ success: false, message: 'Server misconfigured' });
  }
  if (req.headers['x-app-key'] !== expected) {
    return res.status(401).json({ success: false, message: 'Unauthorized' });
  }
  next();
};

// Helper middleware: Admin Protection for Internal Debug Endpoints
const requireAdminKey = (req, res, next) => {
  if (process.env.NODE_ENV !== 'production') {
    return next(); // Allow in local development
  }
  const adminKey = req.headers['x-admin-key'];
  if (!adminKey || adminKey !== process.env.ADMIN_API_KEY) {
    return res.status(403).json({ success: false, message: 'Unauthorized access' });
  }
  next();
};

// =============== ROUTES ===============

// Health check
app.get('/', (req, res) => {
  res.json({ 
    status: 'running', 
    message: 'PharmaPOS Backend API',
    environment: process.env.NODE_ENV || 'development'
  });
});

// Initialize Payment
app.post('/api/chapa/initialize', requireAppKey, async (req, res) => {
  try {
    const { amount, currency, email, firstName, lastName, txRef, phoneNumber } = req.body;

    // Validate required fields
    if (!amount || !currency || !email || !firstName || !lastName || !txRef) {
      return res.status(400).json({
        success: false,
        message: 'Missing required payment fields'
      });
    }

    // Validate amount is a positive number
    const numericAmount = parseFloat(amount);
    if (isNaN(numericAmount) || numericAmount <= 0) {
      return res.status(400).json({
        success: false,
        message: 'Payment amount must be a valid number greater than 0'
      });
    }

    // Validate txRef format
    if (!/^[a-zA-Z0-9_\-]{3,80}$/.test(txRef)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid transaction reference format'
      });
    }

    // Validate email format
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(email)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid email format'
      });
    }

    // Prepare Chapa request payload
    const chapaPayload = {
      amount: numericAmount.toFixed(2),
      currency: currency.toUpperCase().trim(),
      email: email.trim().toLowerCase(),
      first_name: String(firstName).trim().substring(0, 50),
      last_name: String(lastName).trim().substring(0, 50),
      tx_ref: txRef,
      callback_url: process.env.CALLBACK_URL || `http://localhost:3000/api/chapa/webhook`,
      return_url: process.env.RETURN_URL || `http://localhost:8080/#/customerShop`,
      customization: {
        title: 'PharmaPOS',
        description: 'Medicine payment'
      }
    };

    if (phoneNumber) {
      chapaPayload.phone_number = String(phoneNumber).trim().substring(0, 20);
    }

    console.log('📤 Sending payment init to Chapa:', { txRef, amount: chapaPayload.amount });

    // Call Chapa API
    const response = await axios.post(
      `${CHAPA_URL}/transaction/initialize`,
      chapaPayload,
      {
        headers: {
          'Authorization': `Bearer ${CHAPA_SECRET_KEY}`,
          'Content-Type': 'application/json'
        },
        timeout: 10000
      }
    );

    // Store transaction details
    pendingTransactions.set(txRef, {
      amount: numericAmount,
      currency: chapaPayload.currency,
      email: chapaPayload.email,
      firstName: chapaPayload.first_name,
      lastName: chapaPayload.last_name,
      status: 'pending',
      createdAt: new Date()
    });

    res.json({
      success: true,
      data: response.data.data,
      message: response.data.message
    });

  } catch (error) {
    console.error('❌ Error initializing payment:', error.response?.data || error.message);
    res.status(500).json({
      success: false,
      message: error.response?.data?.message || 'Payment initialization failed',
      error: process.env.NODE_ENV === 'production' ? undefined : error.message
    });
  }
});

// Verify Payment
app.get('/api/chapa/verify/:txRef', requireAppKey, async (req, res) => {
  try {
    const { txRef } = req.params;

    if (!txRef || !/^[a-zA-Z0-9_\-]{3,80}$/.test(txRef)) {
      return res.status(400).json({ success: false, message: 'Invalid txRef' });
    }

    // Call Chapa API
    const response = await axios.get(
      `${CHAPA_URL}/transaction/verify/${txRef}`,
      {
        headers: {
          'Authorization': `Bearer ${CHAPA_SECRET_KEY}`,
          'Content-Type': 'application/json'
        },
        timeout: 10000
      }
    );

    const paymentData = response.data.data;
    const isSuccess = paymentData.status && paymentData.status.toLowerCase() === 'success';

    // Update transaction status
    if (pendingTransactions.has(txRef)) {
      const transaction = pendingTransactions.get(txRef);
      transaction.status = paymentData.status;
      transaction.verifiedAt = new Date();
      pendingTransactions.set(txRef, transaction);
    }

    res.json({
      success: true,
      verified: isSuccess,
      data: paymentData,
      message: response.data.message
    });

  } catch (error) {
    console.error('❌ Error verifying payment:', error.response?.data || error.message);
    res.status(500).json({
      success: false,
      verified: false,
      message: error.response?.data?.message || 'Payment verification failed',
      error: process.env.NODE_ENV === 'production' ? undefined : error.message
    });
  }
});

// Webhook Handler (Chapa sends payment updates here)
app.post('/api/chapa/webhook', async (req, res) => {
  try {
    // Optional secret verification if configured
    const webhookSecret = process.env.CHAPA_WEBHOOK_SECRET;
    if (webhookSecret) {
      const incomingSignature = req.headers['x-chapa-signature'];
      if (!incomingSignature || incomingSignature !== webhookSecret) {
        return res.status(401).json({ success: false, message: 'Invalid webhook signature' });
      }
    }

    const { tx_ref, status } = req.body;

    if (tx_ref && pendingTransactions.has(tx_ref)) {
      const transaction = pendingTransactions.get(tx_ref);
      transaction.status = status;
      transaction.webhookReceivedAt = new Date();
      pendingTransactions.set(tx_ref, transaction);
      console.log(`✅ Transaction ${tx_ref} updated to ${status}`);
    }

    res.json({ success: true, message: 'Webhook processed' });

  } catch (error) {
    console.error('❌ Webhook error:', error.message);
    res.status(500).json({ success: false, error: 'Internal processing error' });
  }
});

// Protected Transaction Status Endpoint
app.get('/api/transactions/:txRef', requireAdminKey, (req, res) => {
  const { txRef } = req.params;
  
  if (pendingTransactions.has(txRef)) {
    res.json({
      success: true,
      data: pendingTransactions.get(txRef)
    });
  } else {
    res.status(404).json({
      success: false,
      message: 'Transaction not found'
    });
  }
});

// Protected List All Transactions Endpoint
app.get('/api/transactions', requireAdminKey, (req, res) => {
  const transactions = Array.from(pendingTransactions.entries()).map(([txRef, data]) => ({
    txRef,
    ...data
  }));
  
  res.json({
    success: true,
    count: transactions.length,
    data: transactions
  });
});

// 404 Handler
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'Route not found'
  });
});

// Global Error Handler
app.use((err, req, res, next) => {
  console.error('❌ Server error:', err.message);
  res.status(500).json({
    success: false,
    message: err.message || 'Internal server error'
  });
});

// =============== START SERVER ===============
app.listen(PORT, () => {
  console.log(`🚀 PharmaPOS Backend Server running on port ${PORT}`);
  console.log(`📍 Environment: ${process.env.NODE_ENV || 'development'}`);
  if (process.env.NODE_ENV === 'production') {
    if (!process.env.APP_API_KEY) {
      console.error('⚠️ WARNING: APP_API_KEY is not set - payment endpoints will reject all requests');
    }
    if (!process.env.CHAPA_WEBHOOK_SECRET) {
      console.error('⚠️ WARNING: CHAPA_WEBHOOK_SECRET is not set - webhook signature verification is disabled');
    }
    if (!process.env.ADMIN_API_KEY) {
      console.error('⚠️ WARNING: ADMIN_API_KEY is not set - admin endpoints will reject all requests');
    }
  }
});
