import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ChapaService {
  // Backend server URL - configure at build time:
  //   flutter build windows --dart-define=BACKEND_URL=https://api.yourdomain.com
  //   flutter build apk --dart-define=BACKEND_URL=https://api.yourdomain.com
  // In debug builds it defaults to the local dev server.
  static const String _backendUrl = String.fromEnvironment(
    'BACKEND_URL',
    defaultValue: 'http://localhost:3000',
  );

  // Shared secret sent as 'x-app-key' header (required by backend in production).
  // Build with: --dart-define=APP_API_KEY=<same value as backend APP_API_KEY>
  static const String _appApiKey = String.fromEnvironment(
    'APP_API_KEY',
    defaultValue: '',
  );

  static const String _apiPath = '/api/chapa';
  static const Duration _timeout = Duration(seconds: 15);

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_appApiKey.isNotEmpty) 'x-app-key': _appApiKey,
  };

  /// Check if backend server is running
  Future<bool> checkBackendHealth() async {
    try {
      debugPrint('🔵 Chapa: Checking backend health...');

      final response = await http
          .get(Uri.parse(_backendUrl))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        debugPrint('✅ Chapa: Backend server is running');
        return true;
      }

      debugPrint(
        '❌ Chapa: Backend server returned status ${response.statusCode}',
      );
      return false;
    } catch (e) {
      debugPrint('❌ Chapa: Backend server is not accessible: $e');
      return false;
    }
  }

  /// Initialize a payment
  /// Returns the checkout URL for the customer to complete payment
  Future<String> initializePayment({
    required double amount,
    required String currency,
    required String email,
    required String firstName,
    required String lastName,
    required String txRef,
    String? phoneNumber,
    String? callbackUrl,
    String? returnUrl,
    Map<String, dynamic>? customization,
  }) async {
    try {
      debugPrint('🔵 Chapa: Initializing payment via backend...');
      debugPrint('   Backend URL: $_backendUrl');
      debugPrint('   Amount: $amount $currency');
      debugPrint('   Email: $email');
      debugPrint('   TxRef: $txRef');

      final response = await http
          .post(
            Uri.parse('$_backendUrl$_apiPath/initialize'),
            headers: _headers,
            body: jsonEncode({
              'amount': amount,
              'currency': currency,
              'email': email,
              'firstName': firstName,
              'lastName': lastName,
              'txRef': txRef,
              if (phoneNumber != null) 'phoneNumber': phoneNumber,
            }),
          )
          .timeout(_timeout);

      debugPrint('   Response status: ${response.statusCode}');
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final checkoutUrl = data['data']['checkout_url'] as String;
        debugPrint('✅ Chapa: Payment initialized successfully');
        debugPrint('   Checkout URL: $checkoutUrl');
        return checkoutUrl;
      } else {
        debugPrint('❌ Chapa: Payment initialization failed');
        debugPrint('   Response: ${response.body}');
        throw Exception(
          'Payment initialization failed: ${data['message'] ?? 'Unknown error'}',
        );
      }
    } catch (e) {
      debugPrint('❌ Chapa: Error initializing payment: $e');
      rethrow;
    }
  }

  /// Verify a payment after customer completes checkout
  Future<bool> verifyPayment(String txRef) async {
    try {
      debugPrint('🔵 Chapa: Verifying payment via backend...');
      debugPrint('   TxRef: $txRef');

      final response = await http
          .get(
            Uri.parse('$_backendUrl$_apiPath/verify/$txRef'),
            headers: _headers,
          )
          .timeout(_timeout);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final isVerified = data['verified'] == true;
        final paymentData = data['data'];

        debugPrint('✅ Chapa: Payment verification successful');
        debugPrint('   Verified: $isVerified');
        debugPrint('   Status: ${paymentData['status']}');
        debugPrint(
          '   Amount: ${paymentData['amount']} ${paymentData['currency']}',
        );

        return isVerified;
      } else {
        debugPrint('❌ Chapa: Payment verification failed');
        debugPrint('   Response: ${response.body}');
        return false;
      }
    } catch (e) {
      debugPrint('❌ Chapa: Error verifying payment: $e');
      return false;
    }
  }

  /// Get payment details
  Future<Map<String, dynamic>?> getPaymentDetails(String txRef) async {
    try {
      debugPrint('🔵 Chapa: Fetching payment details via backend...');
      debugPrint('   TxRef: $txRef');

      final response = await http
          .get(
            Uri.parse('$_backendUrl$_apiPath/verify/$txRef'),
            headers: _headers,
          )
          .timeout(_timeout);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        debugPrint('✅ Chapa: Payment details fetched');
        return data['data'] as Map<String, dynamic>;
      } else {
        debugPrint('❌ Chapa: Failed to fetch payment details');
        debugPrint('   Response: ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('❌ Chapa: Error fetching payment details: $e');
      return null;
    }
  }

  /// Generate a unique transaction reference
  static String generateTxRef() {
    return 'tx_${DateTime.now().millisecondsSinceEpoch}';
  }
}
