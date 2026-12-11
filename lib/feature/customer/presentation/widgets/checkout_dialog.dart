import 'package:flutter/material.dart';
import 'package:nova_pos/core/constants/colors.dart';
import 'package:nova_pos/core/services/chapa_service.dart';
import 'package:url_launcher/url_launcher.dart';

class CheckoutDialog extends StatefulWidget {
  final String customerId;
  final String customerEmail;
  final String? customerName; // Optional customer display name
  final double total;
  final Function(String paymentMethod, String paymentId) onPaymentSuccess;

  const CheckoutDialog({
    super.key,
    required this.customerId,
    required this.customerEmail,
    this.customerName,
    required this.total,
    required this.onPaymentSuccess,
  });

  @override
  State<CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends State<CheckoutDialog> {
  String _selectedPaymentMethod = 'chapa';
  bool _isProcessing = false;
  final ChapaService _chapaService = ChapaService();

  // For demo purposes - card info
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Checkout'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Amount:'),
                      Text(
                        '\$${widget.total.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Customer: ${widget.customerEmail}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Payment Method Selection
            const Text(
              'Payment Method',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Payment Methods
            _buildPaymentMethodTile(
              'chapa',
              'Chapa (Telebirr, CBE Birr, Cards)',
              Icons.payment,
            ),
            _buildPaymentMethodTile(
              'stripe',
              'Credit/Debit Card (Stripe)',
              Icons.credit_card,
            ),
            _buildPaymentMethodTile(
              'paypal',
              'PayPal',
              Icons.account_balance_wallet,
            ),
            _buildPaymentMethodTile('cash', 'Cash on Delivery', Icons.money),

            const SizedBox(height: 20),

            // Payment Details (for Chapa)
            if (_selectedPaymentMethod == 'chapa') ...[
              const Text(
                'Chapa Payment',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green.shade50, AppColors.infoBackground],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.payment, size: 48, color: Colors.green),
                    const SizedBox(height: 12),
                    const Text(
                      'Secure Payment via Chapa',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'You will be redirected to Chapa to complete your payment',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        _buildPaymentBadge('Telebirr', Icons.phone_android),
                        _buildPaymentBadge('CBE Birr', Icons.account_balance),
                        _buildPaymentBadge('Ebirr', Icons.wallet),
                        _buildPaymentBadge('Cards', Icons.credit_card),
                      ],
                    ),
                  ],
                ),
              ),
            ],

            // Payment Details (for card payments)
            if (_selectedPaymentMethod == 'stripe') ...[
              const Text(
                'Card Details',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // Card Number
              TextField(
                controller: _cardNumberController,
                decoration: InputDecoration(
                  labelText: 'Card Number',
                  hintText: '1234 5678 9012 3456',
                  prefixIcon: const Icon(Icons.credit_card),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.number,
                maxLength: 19,
              ),

              const SizedBox(height: 12),

              // Expiry and CVV
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _expiryController,
                      decoration: InputDecoration(
                        labelText: 'MM/YY',
                        hintText: '12/25',
                        prefixIcon: const Icon(Icons.calendar_today),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: 5,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _cvvController,
                      decoration: InputDecoration(
                        labelText: 'CVV',
                        hintText: '123',
                        prefixIcon: const Icon(Icons.lock),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: 4,
                      obscureText: true,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Test Card Info
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.infoBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.primaryBlue, size: 20),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Test Mode: Use card 4242 4242 4242 4242',
                        style: TextStyle(fontSize: 12, color: AppColors.primaryBlue),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (_selectedPaymentMethod == 'paypal') ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.infoBackground,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.account_balance_wallet,
                      size: 48,
                      color: AppColors.primaryBlue,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'You will be redirected to PayPal',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (_selectedPaymentMethod == 'cash') ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(Icons.money, size: 48, color: Colors.green),
                    SizedBox(height: 12),
                    Text(
                      'Pay with cash when you receive your order',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isProcessing ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _isProcessing ? null : _processPayment,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryBlue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: _isProcessing
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : Text(_getButtonText()),
        ),
      ],
    );
  }

  Widget _buildStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: Colors.green,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  Widget _buildPaymentBadge(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: Colors.green),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodTile(String value, String title, IconData icon) {
    final isSelected = _selectedPaymentMethod == value;
    return Card(
      elevation: isSelected ? 4 : 1,
      color: isSelected ? AppColors.primaryBlue.withValues(alpha: 0.1) : null,
      child: RadioListTile<String>(
        value: value,
        groupValue: _selectedPaymentMethod,
        onChanged: (val) {
          setState(() {
            _selectedPaymentMethod = val!;
          });
        },
        title: Row(
          children: [
            Icon(icon, color: isSelected ? AppColors.primaryBlue : Colors.grey),
            const SizedBox(width: 12),
            Text(title),
          ],
        ),
        activeColor: AppColors.primaryBlue,
      ),
    );
  }

  String _getButtonText() {
    switch (_selectedPaymentMethod) {
      case 'stripe':
        return 'Pay \$${widget.total.toStringAsFixed(2)}';
      case 'paypal':
        return 'Pay with PayPal';
      case 'cash':
        return 'Place Order';
      default:
        return 'Proceed';
    }
  }

  Future<void> _processPayment() async {
    setState(() {
      _isProcessing = true;
    });

    try {
      String? paymentId; // Made nullable to handle early returns

      switch (_selectedPaymentMethod) {
        case 'chapa':
          // Check if backend is running
          final backendHealthy = await _chapaService.checkBackendHealth();

          if (!backendHealthy) {
            setState(() {
              _isProcessing = false;
            });

            // Show backend error dialog
            final startBackend = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                title: const Row(
                  children: [
                    Icon(Icons.warning, color: Colors.orange),
                    SizedBox(width: 8),
                    Text('Backend Not Running'),
                  ],
                ),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'The payment backend server is not running.',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'To process real Chapa payments, you need to:',
                        style: TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 12),
                      _buildStep('1', 'Open a terminal in the backend folder'),
                      _buildStep('2', 'Run: npm install (first time only)'),
                      _buildStep('3', 'Run: npm start'),
                      _buildStep('4', 'Wait for server to start'),
                      _buildStep('5', 'Try payment again'),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.infoBackground,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '💡 Backend URL:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'http://localhost:3000',
                              style: TextStyle(
                                fontSize: 11,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('I Started Backend'),
                  ),
                ],
              ),
            );

            if (startBackend != true) {
              return;
            }

            // User claims they started backend, try again
            setState(() {
              _isProcessing = true;
            });
          }

          // Generate transaction reference
          final txRef = ChapaService.generateTxRef();

          // Parse customer name
          final customerName =
              widget.customerName ?? widget.customerEmail.split('@')[0];
          final nameParts = customerName.split(' ');
          final firstName = nameParts.isNotEmpty ? nameParts[0] : 'Customer';
          final lastName = nameParts.length > 1
              ? nameParts.sublist(1).join(' ')
              : 'User';

          try {
            // Initialize payment
            final checkoutUrl = await _chapaService.initializePayment(
              amount: widget.total,
              currency: 'ETB',
              email: widget.customerEmail,
              firstName: firstName,
              lastName: lastName,
              txRef: txRef,
            );

            setState(() {
              _isProcessing = false;
            });

            // Launch Chapa checkout in browser
            final url = Uri.parse(checkoutUrl);
            if (await canLaunchUrl(url)) {
              await launchUrl(url, mode: LaunchMode.externalApplication);

              // Show verification dialog
              if (mounted) {
                final verified = await showDialog<bool>(
                  context: context,
                  barrierDismissible: false,
                  builder: (ctx) => AlertDialog(
                    title: const Row(
                      children: [
                        Icon(Icons.payment, color: Colors.green),
                        SizedBox(width: 8),
                        Text('Complete Payment'),
                      ],
                    ),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Please complete your payment in the Chapa page that opened in your browser.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(
                          'Amount: ${widget.total.toStringAsFixed(2)} ETB',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel Payment'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('I Completed Payment'),
                      ),
                    ],
                  ),
                );

                if (verified == true) {
                  // Verify payment with backend
                  setState(() {
                    _isProcessing = true;
                  });

                  final isPaymentVerified = await _chapaService.verifyPayment(
                    txRef,
                  );

                  setState(() {
                    _isProcessing = false;
                  });

                  if (isPaymentVerified) {
                    paymentId = txRef;
                    widget.onPaymentSuccess('chapa', paymentId);
                    return;
                  } else {
                    throw Exception(
                      'Payment verification failed. Please contact support if money was deducted.',
                    );
                  }
                } else {
                  return;
                }
              }
            } else {
              throw Exception('Could not open payment page');
            }
          } catch (e) {
            throw Exception('Payment error: $e');
          }

        case 'stripe':
          // In real app, integrate with Stripe SDK
          // For demo, generate fake payment ID
          if (_cardNumberController.text.isEmpty) {
            throw Exception('Please enter card details');
          }
          // Simulate payment processing
          await Future.delayed(const Duration(seconds: 2));
          paymentId = 'stripe_${DateTime.now().millisecondsSinceEpoch}';
          break;

        case 'paypal':
          // In real app, integrate with PayPal SDK
          await Future.delayed(const Duration(seconds: 2));
          paymentId = 'paypal_${DateTime.now().millisecondsSinceEpoch}';
          break;

        case 'cash':
          paymentId = 'cash_${DateTime.now().millisecondsSinceEpoch}';
          break;

        default:
          paymentId = 'unknown_${DateTime.now().millisecondsSinceEpoch}';
      }

      // Call success callback only if paymentId was assigned
      if (paymentId != null) {
        widget.onPaymentSuccess(_selectedPaymentMethod, paymentId);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment failed: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }
}
