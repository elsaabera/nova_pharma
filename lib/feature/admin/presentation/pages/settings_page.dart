import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:nova_pos/core/constants/colors.dart';
import 'package:nova_pos/core/theme/text_styles.dart';
import 'package:nova_pos/core/theme/theme_cubit.dart';
import 'package:nova_pos/core/responsive/responsive_layout.dart';
import 'package:nova_pos/core/widgets/toast_helper.dart';
import 'package:nova_pos/core/services/network_service.dart';
import 'package:nova_pos/feature/auth/data/helpers/firebase_helper.dart';
import 'package:nova_pos/feature/pos/data/sources/local_data_source.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late Box _settingsBox;
  bool _isLoading = true;

  // Store Controllers
  final _storeNameController = TextEditingController();
  final _storeBranchController = TextEditingController();
  final _storePhoneController = TextEditingController();
  final _storeAddressController = TextEditingController();
  final _tinNumberController = TextEditingController();
  final _receiptFooterController = TextEditingController();

  // POS Controllers & State
  String _selectedCurrency = 'ETB';
  final _taxRateController = TextEditingController();
  final _lowStockThresholdController = TextEditingController();
  bool _enableTaxByDefault = true;
  bool _audioFeedback = true;
  bool _autoPrintReceipt = false;

  // App Preferences
  bool _darkMode = false;
  bool _lowStockAlerts = true;
  int _expiryAlertDays = 60;
  int _returnWindowDays = 14;

  // Network State
  bool _isCheckingNetwork = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      if (!Hive.isBoxOpen('settings')) {
        _settingsBox = await Hive.openBox('settings');
      } else {
        _settingsBox = Hive.box('settings');
      }

      // Load Store Info
      _storeNameController.text =
          _settingsBox.get('storeName', defaultValue: 'PharmaPOS Pharmacy');
      _storeBranchController.text =
          _settingsBox.get('storeBranch', defaultValue: 'Main Branch');
      _storePhoneController.text =
          _settingsBox.get('storePhone', defaultValue: '+251 911 234 567');
      _storeAddressController.text =
          _settingsBox.get('storeAddress', defaultValue: 'Addis Ababa, Ethiopia');
      _tinNumberController.text =
          _settingsBox.get('tinNumber', defaultValue: '0012345678');
      _receiptFooterController.text = _settingsBox.get(
        'receiptFooter',
        defaultValue: 'Thank you for your visit. Get well soon!',
      );

      // Load POS Preferences
      _selectedCurrency =
          _settingsBox.get('currency', defaultValue: 'ETB');
      _taxRateController.text =
          _settingsBox.get('taxRate', defaultValue: '15.0').toString();
      _lowStockThresholdController.text =
          _settingsBox.get('lowStockThreshold', defaultValue: '10').toString();
      _enableTaxByDefault =
          _settingsBox.get('enableTaxByDefault', defaultValue: true);
      _audioFeedback = _settingsBox.get('audioFeedback', defaultValue: true);
      _autoPrintReceipt =
          _settingsBox.get('autoPrintReceipt', defaultValue: false);

      // Preferences
      _darkMode = _settingsBox.get('darkMode', defaultValue: false);
      _lowStockAlerts = _settingsBox.get('lowStockAlerts', defaultValue: true);
      _expiryAlertDays = _settingsBox.get('expiryAlertDays', defaultValue: 60);
      _returnWindowDays =
          _settingsBox.get('returnWindowDays', defaultValue: 14);

      if (mounted) {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint('Error loading settings: $e');
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _storeNameController.dispose();
    _storeBranchController.dispose();
    _storePhoneController.dispose();
    _storeAddressController.dispose();
    _tinNumberController.dispose();
    _receiptFooterController.dispose();
    _taxRateController.dispose();
    _lowStockThresholdController.dispose();
    super.dispose();
  }

  // Save Store Settings
  Future<void> _saveStoreSettings() async {
    await _settingsBox.put('storeName', _storeNameController.text.trim());
    await _settingsBox.put('storeBranch', _storeBranchController.text.trim());
    await _settingsBox.put('storePhone', _storePhoneController.text.trim());
    await _settingsBox.put('storeAddress', _storeAddressController.text.trim());
    await _settingsBox.put('tinNumber', _tinNumberController.text.trim());
    await _settingsBox.put(
      'receiptFooter',
      _receiptFooterController.text.trim(),
    );

    if (mounted) {
      motionSnackBarSuccess(context, 'Store information saved successfully');
    }
  }

  // Save POS Settings
  Future<void> _savePosSettings() async {
    await _settingsBox.put('currency', _selectedCurrency);
    await _settingsBox.put('taxRate', _taxRateController.text.trim());
    await _settingsBox.put(
      'lowStockThreshold',
      _lowStockThresholdController.text.trim(),
    );
    await _settingsBox.put('enableTaxByDefault', _enableTaxByDefault);
    await _settingsBox.put('audioFeedback', _audioFeedback);
    await _settingsBox.put('autoPrintReceipt', _autoPrintReceipt);

    if (mounted) {
      motionSnackBarSuccess(context, 'POS configuration saved successfully');
    }
  }

  // Save App Preferences
  Future<void> _savePreferences() async {
    await _settingsBox.put('darkMode', _darkMode);
    await _settingsBox.put('lowStockAlerts', _lowStockAlerts);
    await _settingsBox.put('expiryAlertDays', _expiryAlertDays);
    await _settingsBox.put('returnWindowDays', _returnWindowDays);

    if (mounted) {
      motionSnackBarSuccess(context, 'Preferences updated successfully');
    }
  }

  // Edit Profile Dialog
  void _showEditProfileDialog(User user) {
    final nameController =
        TextEditingController(text: user.displayName ?? '');

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Edit Account Profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Email Address',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 4),
            Text(
              user.email ?? 'No email',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Display Name',
                hintText: 'Enter your full name',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await user.updateDisplayName(nameController.text.trim());
                if (mounted) {
                  setState(() {});
                  Navigator.pop(dialogContext);
                  motionSnackBarSuccess(context, 'Profile updated successfully');
                }
              } catch (e) {
                if (mounted) {
                  motionSnackBarError(context, 'Failed to update profile: $e');
                }
              }
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  // Change Password Dialog
  void _showChangePasswordDialog(User user) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.lock_reset, color: AppColors.primaryBlue),
            SizedBox(width: 8),
            Text('Change Password'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'A password reset link will be sent to your account email:\n\n${user.email}',
              style: const TextStyle(fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 12),
            Text(
              'Click "Send Reset Email" to proceed. You will receive instructions to set your new password.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              try {
                await FirebaseHelper.sendPasswordReset(user.email!);
                if (mounted) {
                  Navigator.pop(dialogContext);
                  motionSnackBarSuccess(
                    context,
                    'Password reset email sent to ${user.email}',
                  );
                }
              } catch (e) {
                if (mounted) {
                  motionSnackBarError(context, 'Error: $e');
                }
              }
            },
            icon: const Icon(Icons.email_outlined, size: 18),
            label: const Text('Send Reset Email'),
          ),
        ],
      ),
    );
  }

  // Clear Cache Dialog
  void _showClearCacheDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange),
            SizedBox(width: 8),
            Text('Clear Local Data'),
          ],
        ),
        content: const Text(
          'This will purge locally cached invoices and products from this device. '
          'Active data stored on Firebase Cloud Firestore will remain safe.\n\nAre you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              try {
                await LocalDataSource().clearAllData();
                if (mounted) {
                  Navigator.pop(dialogContext);
                  motionSnackBarSuccess(context, 'Local cache purged successfully');
                }
              } catch (e) {
                if (mounted) {
                  motionSnackBarError(context, 'Error clearing cache: $e');
                }
              }
            },
            child: const Text('Clear Cache'),
          ),
        ],
      ),
    );
  }

  // Test Network Connection
  Future<void> _testNetworkConnection() async {
    setState(() => _isCheckingNetwork = true);
    final stopwatch = Stopwatch()..start();
    final isOnline = await NetworkService().checkConnection();
    stopwatch.stop();

    if (mounted) {
      setState(() => _isCheckingNetwork = false);
      if (isOnline) {
        motionSnackBarSuccess(
          context,
          'Connection Active! Response: ${stopwatch.elapsedMilliseconds}ms',
        );
      } else {
        motionSnackBarError(context, 'Offline: Unable to reach internet hosts');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final isMobile = ResponsiveHelper.isMobile(context);
    final currentUser = FirebaseHelper.getCurrentUser();
    final userEmail = currentUser?.email ?? 'admin@pharmpos.com';
    final userDisplayName =
        currentUser?.displayName?.isNotEmpty == true
            ? currentUser!.displayName!
            : userEmail.split('@').first;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16.0 : 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Page Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Settings & Configuration',
                      style: AppStyles.heading1.copyWith(
                        fontSize: isMobile ? 22 : 26,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Manage store information, POS parameters, security and system options',
                      style: AppStyles.bodyMedium,
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () {
                    _saveStoreSettings();
                    _savePosSettings();
                    _savePreferences();
                  },
                  icon: const Icon(Icons.save, size: 18),
                  label: Text(isMobile ? 'Save All' : 'Save All Settings'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 1. Account & Security Card
            _buildCard(
              title: 'Account & Security',
              subtitle: 'Manage your administrator profile and credentials',
              icon: Icons.person_outline,
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.primaryBlue,
                        child: Text(
                          userDisplayName.isNotEmpty
                              ? userDisplayName[0].toUpperCase()
                              : 'A',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  userDisplayName,
                                  style: AppStyles.bodyLarge.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryBlueLight
                                        .withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'ADMIN',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primaryBlue,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(userEmail, style: AppStyles.bodyMedium),
                          ],
                        ),
                      ),
                      if (currentUser != null) ...[
                        OutlinedButton.icon(
                          onPressed: () => _showEditProfileDialog(currentUser),
                          icon: const Icon(Icons.edit, size: 16),
                          label: const Text('Edit Profile'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: () =>
                              _showChangePasswordDialog(currentUser),
                          icon: const Icon(Icons.lock_reset, size: 16),
                          label: const Text('Change Password'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Theme & Display Appearance Card
            _buildThemeCard(context, isMobile),
            const SizedBox(height: 20),

            // 2. Pharmacy / Store Information Card
            _buildCard(
              title: 'Pharmacy & Store Profile',
              subtitle: 'Business identity appearing on receipts and invoices',
              icon: Icons.storefront_outlined,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _storeNameController,
                          decoration: const InputDecoration(
                            labelText: 'Pharmacy Name',
                            hintText: 'e.g. PharmaPOS Pharmacy',
                            prefixIcon: Icon(Icons.local_pharmacy_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: _storeBranchController,
                          decoration: const InputDecoration(
                            labelText: 'Branch Name',
                            hintText: 'e.g. Main Branch',
                            prefixIcon: Icon(Icons.business_outlined),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _storePhoneController,
                          decoration: const InputDecoration(
                            labelText: 'Phone Number',
                            hintText: 'e.g. +251 911 234 567',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: _tinNumberController,
                          decoration: const InputDecoration(
                            labelText: 'TIN / Tax Number',
                            hintText: 'e.g. 0012345678',
                            prefixIcon: Icon(Icons.receipt_long_outlined),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _storeAddressController,
                    decoration: const InputDecoration(
                      labelText: 'Store Physical Address',
                      hintText: 'e.g. Bole Medhanialem, Suite 101',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _receiptFooterController,
                    decoration: const InputDecoration(
                      labelText: 'Receipt Footer Message',
                      hintText: 'e.g. Thank you for your purchase. Get well soon!',
                      prefixIcon: Icon(Icons.notes_outlined),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: _saveStoreSettings,
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Save Store Info'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 3. POS & Billing Configuration Card
            _buildCard(
              title: 'POS & Billing Configuration',
              subtitle: 'Sales tax, default currency, and terminal behaviors',
              icon: Icons.point_of_sale_outlined,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedCurrency,
                          decoration: const InputDecoration(
                            labelText: 'Operating Currency',
                            prefixIcon: Icon(Icons.monetization_on_outlined),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'ETB', child: Text('ETB (Ethiopian Birr)')),
                            DropdownMenuItem(value: 'USD', child: Text(r'USD ($)')),
                            DropdownMenuItem(value: 'EUR', child: Text('EUR (€)')),
                            DropdownMenuItem(value: 'GBP', child: Text('GBP (£)')),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _selectedCurrency = val);
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: _taxRateController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Tax / VAT Rate (%)',
                            hintText: 'e.g. 15',
                            prefixIcon: Icon(Icons.percent),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextField(
                          controller: _lowStockThresholdController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Low Stock Alert Threshold',
                            hintText: 'e.g. 10 units',
                            prefixIcon: Icon(Icons.inventory_2_outlined),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    value: _enableTaxByDefault,
                    onChanged: (val) => setState(() => _enableTaxByDefault = val),
                    title: const Text('Apply Sales Tax Automatically'),
                    subtitle: const Text('Automatically compute VAT on invoice lines'),
                    secondary: const Icon(Icons.calculate_outlined),
                  ),
                  const Divider(),
                  SwitchListTile(
                    value: _audioFeedback,
                    onChanged: (val) => setState(() => _audioFeedback = val),
                    title: const Text('Audio Feedback on Scan & Cart Action'),
                    subtitle: const Text('Play confirmation sound when item is added to cart'),
                    secondary: const Icon(Icons.volume_up_outlined),
                  ),
                  const Divider(),
                  SwitchListTile(
                    value: _autoPrintReceipt,
                    onChanged: (val) => setState(() => _autoPrintReceipt = val),
                    title: const Text('Auto-Prompt / Print Receipt'),
                    subtitle: const Text('Instantly display receipt preview upon checkout completion'),
                    secondary: const Icon(Icons.print_outlined),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: _savePosSettings,
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Save POS Preferences'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 4. Alerts & Thresholds
            _buildCard(
              title: 'Alerts & Policy Preferences',
              subtitle: 'Expiration lead times and customer refund allowances',
              icon: Icons.notifications_active_outlined,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: _expiryAlertDays,
                          decoration: const InputDecoration(
                            labelText: 'Expiry Warning Window',
                            prefixIcon: Icon(Icons.event_available_outlined),
                          ),
                          items: const [
                            DropdownMenuItem(value: 30, child: Text('Warn 30 days before expiry')),
                            DropdownMenuItem(value: 60, child: Text('Warn 60 days before expiry')),
                            DropdownMenuItem(value: 90, child: Text('Warn 90 days before expiry')),
                            DropdownMenuItem(value: 180, child: Text('Warn 180 days before expiry')),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _expiryAlertDays = val);
                          },
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: _returnWindowDays,
                          decoration: const InputDecoration(
                            labelText: 'Customer Return Window',
                            prefixIcon: Icon(Icons.assignment_return_outlined),
                          ),
                          items: const [
                            DropdownMenuItem(value: 7, child: Text('7 days from purchase')),
                            DropdownMenuItem(value: 14, child: Text('14 days from purchase')),
                            DropdownMenuItem(value: 30, child: Text('30 days from purchase')),
                            DropdownMenuItem(value: 60, child: Text('60 days from purchase')),
                          ],
                          onChanged: (val) {
                            if (val != null) setState(() => _returnWindowDays = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    value: _lowStockAlerts,
                    onChanged: (val) => setState(() => _lowStockAlerts = val),
                    title: const Text('Low Inventory Push Alerts'),
                    subtitle: const Text('Highlight low inventory badges on dashboard and alerts bar'),
                    secondary: const Icon(Icons.warning_amber_rounded),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      onPressed: _savePreferences,
                      icon: const Icon(Icons.check, size: 16),
                      label: const Text('Save Alert Policies'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 5. System Health, Diagnostics & Maintenance
            _buildCard(
              title: 'System Health & Local Storage',
              subtitle: 'Database connection, synchronization, and local storage management',
              icon: Icons.dns_outlined,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: NetworkService().isOnline
                                    ? AppColors.success.withOpacity(0.12)
                                    : Colors.red.withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                NetworkService().isOnline
                                    ? Icons.cloud_done
                                    : Icons.cloud_off,
                                color: NetworkService().isOnline
                                    ? AppColors.success
                                    : Colors.red,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Internet Connectivity: ',
                                      style: AppStyles.bodyLarge.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      NetworkService().isOnline
                                          ? 'ONLINE (Connected)'
                                          : 'OFFLINE',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: NetworkService().isOnline
                                            ? AppColors.success
                                            : Colors.red,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Cloud Firestore & DNS ping check',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        OutlinedButton.icon(
                          onPressed: _isCheckingNetwork
                              ? null
                              : _testNetworkConnection,
                          icon: _isCheckingNetwork
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.refresh, size: 16),
                          label: Text(
                            _isCheckingNetwork ? 'Checking...' : 'Test Connection',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'PharmaPOS Enterprise Terminal',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            'Version 1.2.0 • Release Build 2026.11 • Hive Local Cache',
                            style: AppStyles.bodySmall,
                          ),
                        ],
                      ),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                        ),
                        onPressed: _showClearCacheDialog,
                        icon: const Icon(Icons.delete_outline, size: 16),
                        label: const Text('Purge Local Cache'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // Theme & Appearance Card
  Widget _buildThemeCard(BuildContext context, bool isMobile) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, currentMode) {
        return _buildCard(
          title: 'Theme & Display Appearance',
          subtitle:
              'Toggle between Light and Night mode or match your operating system',
          icon: Icons.palette_outlined,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 16,
                runSpacing: 12,
                children: [
                  _buildThemeOptionTile(
                    title: 'Light Mode',
                    description:
                        'Clean slate & BlueBlack for high daytime clarity',
                    icon: Icons.wb_sunny_rounded,
                    iconColor: const Color(0xFFF59E0B),
                    isSelected: currentMode == ThemeMode.light,
                    onTap: () =>
                        context.read<ThemeCubit>().setThemeMode(ThemeMode.light),
                    width: isMobile ? double.infinity : 240,
                  ),
                  _buildThemeOptionTile(
                    title: 'Night Mode',
                    description:
                        'Deep BlueBlack OLED palette, reduced eye fatigue',
                    icon: Icons.nightlight_round,
                    iconColor: const Color(0xFF38BDF8),
                    isSelected: currentMode == ThemeMode.dark,
                    onTap: () =>
                        context.read<ThemeCubit>().setThemeMode(ThemeMode.dark),
                    width: isMobile ? double.infinity : 240,
                  ),
                  _buildThemeOptionTile(
                    title: 'System Preference',
                    description:
                        'Automatically follows your system dark/light mode',
                    icon: Icons.brightness_auto_rounded,
                    iconColor: AppColors.primaryBlue,
                    isSelected: currentMode == ThemeMode.system,
                    onTap: () => context
                        .read<ThemeCubit>()
                        .setThemeMode(ThemeMode.system),
                    width: isMobile ? double.infinity : 240,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildThemeOptionTile({
    required String title,
    required String description,
    required IconData icon,
    required Color iconColor,
    required bool isSelected,
    required VoidCallback onTap,
    required double width,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: width,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryBlue.withOpacity(0.08)
              : AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primaryBlue : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: 24),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: isSelected
                          ? AppColors.primaryBlue
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                if (isSelected)
                  const Icon(
                    Icons.check_circle,
                    color: AppColors.accentGreen,
                    size: 20,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Consistent modern card container
  Widget _buildCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.cardShadow,
      ),
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryBlueLight.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.primaryBlue, size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.2,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}
