import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/colors.dart';
import '../../../inventory/presentation/cubits/supplier_cubit.dart';
import '../../../inventory/presentation/cubits/supplier_state.dart';
import '../../../inventory/presentation/cubits/category_cubit.dart';
import '../../../inventory/presentation/cubits/category_state.dart';
import '../../../pos/data/models/product_model.dart';
import '../../../pos/presentation/cubits/pos_cubit.dart';
import '../../../pos/presentation/widgets/barcode_scanner_dialog.dart';

class ProductDialog extends StatefulWidget {
  final ProductModel? product;
  final String? initialBarcode;
  final void Function(ProductModel) onSubmit;

  const ProductDialog({
    super.key,
    this.product,
    this.initialBarcode,
    required this.onSubmit,
  });

  @override
  State<ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<ProductDialog> {
  final _formKey = GlobalKey<FormState>();
  final FocusNode _keyboardFocusNode = FocusNode();
  final StringBuffer _scannerBuffer = StringBuffer();
  DateTime _lastScannerKeyTime = DateTime.now();

  late TextEditingController _nameController;
  late TextEditingController _barcodeController;
  late TextEditingController _companyController;
  late TextEditingController _priceController;
  late TextEditingController _stockController;
  late TextEditingController _quantityController;
  late TextEditingController _imageController;
  late TextEditingController _reorderLevelController;
  late TextEditingController _costPriceController;
  late TextEditingController _descriptionController;
  late TextEditingController _skuController;

  bool _requiresPrescription = false;
  bool _isActive = true;
  String? _selectedDosageForm;
  String? _selectedSupplierId;
  String? _selectedCategoryId;

  final List<String> _dosageForms = [
    'Tablet',
    'Capsule',
    'Syrup',
    'Injection',
    'Cream',
    'Ointment',
    'Drops',
    'Inhaler',
    'Suppository',
    'Patch',
    'Other',
  ];

  bool get isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameController = TextEditingController(text: p?.name ?? '');
    _barcodeController = TextEditingController(
      text: widget.initialBarcode ?? p?.barcode ?? '',
    );
    _companyController = TextEditingController(text: p?.company ?? '');
    _priceController = TextEditingController(
      text: p?.price != null ? p!.price.toStringAsFixed(2) : '',
    );
    _stockController = TextEditingController(
      text: p?.stock != null ? p!.stock.toString() : '',
    );
    _quantityController = TextEditingController(
      text: p?.quantity != null ? p!.quantity.toString() : '',
    );
    _imageController = TextEditingController(text: p?.imageUrl ?? '');
    _reorderLevelController = TextEditingController(
      text: p?.reorderLevel != null ? p!.reorderLevel.toString() : '',
    );
    _costPriceController = TextEditingController(
      text: p?.costPrice != null ? p!.costPrice!.toStringAsFixed(2) : '',
    );
    _descriptionController = TextEditingController(text: p?.description ?? '');
    _skuController = TextEditingController(text: p?.sku ?? '');
    _requiresPrescription = p?.requiresPrescription ?? false;
    _isActive = p?.isActive ?? true;
    _selectedDosageForm = p?.dosageForm;
    _selectedSupplierId = p?.supplierId;
    _selectedCategoryId = p?.categoryId;

    // Load suppliers and categories
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SupplierCubit>().loadSuppliers();
      context.read<CategoryCubit>().loadCategories();
    });
  }

  @override
  void dispose() {
    _keyboardFocusNode.dispose();
    _nameController.dispose();
    _barcodeController.dispose();
    _companyController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _quantityController.dispose();
    _imageController.dispose();
    _reorderLevelController.dispose();
    _costPriceController.dispose();
    _descriptionController.dispose();
    _skuController.dispose();
    super.dispose();
  }

  void _handleHardwareScan(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    final now = DateTime.now();
    if (now.difference(_lastScannerKeyTime).inMilliseconds > 150) {
      _scannerBuffer.clear();
    }
    _lastScannerKeyTime = now;

    if (event.logicalKey == LogicalKeyboardKey.enter) {
      final code = _scannerBuffer.toString().trim();
      _scannerBuffer.clear();
      if (code.length >= 3) {
        _applyScannedBarcode(code);
      }
    } else if (event.character != null && event.character!.isNotEmpty) {
      _scannerBuffer.write(event.character);
    }
  }

  void _applyScannedBarcode(String code) {
    setState(() {
      _barcodeController.text = code;
    });

    // Check if this product already exists in inventory
    final posCubit = context.read<PosCubit>();
    final match = posCubit.state.products.cast<ProductModel?>().firstWhere(
      (p) => p != null && p.barcode.toLowerCase() == code.toLowerCase(),
      orElse: () => null,
    );

    if (match != null) {
      setState(() {
        _nameController.text = match.name;
        _companyController.text = match.company;
        _priceController.text = match.price.toStringAsFixed(2);
        _stockController.text = match.stock.toString();
        _quantityController.text = match.quantity.toString();
        _costPriceController.text =
            match.costPrice != null ? match.costPrice!.toStringAsFixed(2) : '';
        _reorderLevelController.text = match.reorderLevel != null
            ? match.reorderLevel.toString()
            : '';
        _skuController.text = match.sku ?? '';
        _descriptionController.text = match.description ?? '';
        _selectedDosageForm = match.dosageForm;
        _selectedSupplierId = match.supplierId;
        _selectedCategoryId = match.categoryId;
        _requiresPrescription = match.requiresPrescription;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("✓ Found existing product: '${match.name}'. Details loaded!"),
          backgroundColor: AppColors.primaryBlue,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _openBarcodeScanner() async {
    final code = await BarcodeScannerDialog.scan(
      context,
      title: 'Scan Barcode to Fill Product',
      subtitle: 'Use barcode gun or enter code to auto-populate product details',
    );
    if (code != null && code.trim().isNotEmpty) {
      _applyScannedBarcode(code.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardListener(
      focusNode: _keyboardFocusNode,
      autofocus: true,
      onKeyEvent: _handleHardwareScan,
      child: Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640, maxHeight: 720),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withValues(alpha: 0.08),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isEditing ? Icons.edit : Icons.add_box,
                    color: AppColors.primaryBlue,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      isEditing ? 'Edit Product' : 'Add New Product',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),

            // Form Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── BASIC INFO ──
                      _buildSectionHeader(
                        'Basic Information',
                        Icons.info_outline,
                      ),
                      const SizedBox(height: 12),

                      _buildTextField(
                        controller: _nameController,
                        label: 'Product Name *',
                        hint: 'e.g., Paracetamol 500mg',
                        icon: Icons.medication,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Name is required'
                            : null,
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _barcodeController,
                              label: 'Barcode *',
                              hint: 'Scan with gun or type',
                              icon: Icons.qr_code,
                              enabled: !isEditing,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  Icons.qr_code_scanner,
                                  color: AppColors.primaryBlue,
                                ),
                                tooltip: 'Scan Barcode',
                                onPressed: _openBarcodeScanner,
                              ),
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Required'
                                  : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              controller: _skuController,
                              label: 'SKU',
                              hint: 'Optional',
                              icon: Icons.tag,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      _buildTextField(
                        controller: _companyController,
                        label: 'Manufacturer / Company *',
                        hint: 'e.g., Pfizer',
                        icon: Icons.business,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Company is required'
                            : null,
                      ),
                      const SizedBox(height: 12),

                      _buildTextField(
                        controller: _descriptionController,
                        label: 'Description',
                        hint: 'Optional product description',
                        icon: Icons.description_outlined,
                        maxLines: 2,
                      ),
                      const SizedBox(height: 20),

                      // ── SUPPLIER & CATEGORY ──
                      _buildSectionHeader(
                        'Supplier & Category',
                        Icons.category,
                      ),
                      const SizedBox(height: 12),

                      // Supplier dropdown
                      BlocBuilder<SupplierCubit, SupplierState>(
                        builder: (context, state) {
                          final activeSuppliers = state.suppliers
                              .where((s) => s.isActive)
                              .toList();

                          return DropdownButtonFormField<String>(
                            value: _selectedSupplierId,
                            decoration: InputDecoration(
                              labelText: 'Supplier',
                              hintText: state.isLoading
                                  ? 'Loading suppliers...'
                                  : 'Select supplier (optional)',
                              prefixIcon: const Icon(Icons.business_outlined),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              filled: true,
                              fillColor: AppColors.cardBackground,
                            ),
                            items: [
                              const DropdownMenuItem(
                                value: null,
                                child: Text('-- No Supplier --'),
                              ),
                              ...activeSuppliers.map(
                                (s) => DropdownMenuItem(
                                  value: s.id,
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.business,
                                        size: 16,
                                        color: AppColors.primaryBlue,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          s.name,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (val) =>
                                setState(() => _selectedSupplierId = val),
                          );
                        },
                      ),
                      const SizedBox(height: 12),

                      // Category dropdown
                      BlocBuilder<CategoryCubit, CategoryState>(
                        builder: (context, state) {
                          final activeCategories = state.categories
                              .where((c) => c.isActive)
                              .toList();

                          return DropdownButtonFormField<String>(
                            value: _selectedCategoryId,
                            decoration: InputDecoration(
                              labelText: 'Category',
                              hintText: state.isLoading
                                  ? 'Loading categories...'
                                  : 'Select category (optional)',
                              prefixIcon: const Icon(Icons.category_outlined),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              filled: true,
                              fillColor: AppColors.cardBackground,
                            ),
                            items: [
                              const DropdownMenuItem(
                                value: null,
                                child: Text('-- No Category --'),
                              ),
                              ...activeCategories.map(
                                (c) => DropdownMenuItem(
                                  value: c.id,
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.label_outline,
                                        size: 16,
                                        color: AppColors.accentCyan,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          c.name,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (val) =>
                                setState(() => _selectedCategoryId = val),
                          );
                        },
                      ),
                      const SizedBox(height: 20),

                      // ── PRICING & STOCK ──
                      _buildSectionHeader(
                        'Pricing & Stock',
                        Icons.attach_money,
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _priceController,
                              label: 'Selling Price (ETB) *',
                              hint: '0.00',
                              icon: Icons.sell,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d+\.?\d{0,2}'),
                                ),
                              ],
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Required';
                                }
                                final val = double.tryParse(v);
                                if (val == null || val <= 0) {
                                  return 'Must be > 0';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              controller: _costPriceController,
                              label: 'Cost Price (ETB)',
                              hint: 'Optional',
                              icon: Icons.price_check,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d+\.?\d{0,2}'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              controller: _stockController,
                              label: 'Current Stock *',
                              hint: '0',
                              icon: Icons.inventory,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Required';
                                }
                                final val = int.tryParse(v);
                                if (val == null || val < 0) {
                                  return 'Must be ≥ 0';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildTextField(
                              controller: _quantityController,
                              label: 'Unit Qty per Pack *',
                              hint: 'e.g., 30 (tablets)',
                              icon: Icons.numbers,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) {
                                  return 'Required';
                                }
                                final val = int.tryParse(v);
                                if (val == null || val <= 0) {
                                  return 'Must be > 0';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      _buildTextField(
                        controller: _reorderLevelController,
                        label: 'Reorder Level',
                        hint: 'Alert when stock falls at or below this number',
                        icon: Icons.notification_important_outlined,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        helperText:
                            'Low stock alert triggers when stock ≤ this value',
                      ),
                      const SizedBox(height: 20),

                      // ── PHARMACY INFO ──
                      _buildSectionHeader(
                        'Pharmacy Details',
                        Icons.local_pharmacy,
                      ),
                      const SizedBox(height: 12),

                      DropdownButtonFormField<String>(
                        value: _selectedDosageForm,
                        decoration: InputDecoration(
                          labelText: 'Dosage Form',
                          hintText: 'Select form',
                          prefixIcon: const Icon(Icons.science_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: AppColors.cardBackground,
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: null,
                            child: Text('-- Select --'),
                          ),
                          ..._dosageForms.map(
                            (form) => DropdownMenuItem(
                              value: form,
                              child: Text(form),
                            ),
                          ),
                        ],
                        onChanged: (val) =>
                            setState(() => _selectedDosageForm = val),
                      ),
                      const SizedBox(height: 12),

                      _buildTextField(
                        controller: _imageController,
                        label: 'Image URL',
                        hint: 'https://... (optional)',
                        icon: Icons.image_outlined,
                      ),
                      const SizedBox(height: 16),

                      // Toggles
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            SwitchListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                'Requires Prescription',
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                'Customer must present a valid prescription',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              secondary: Icon(
                                Icons.receipt_long_outlined,
                                color: _requiresPrescription
                                    ? AppColors.accentOrange
                                    : AppColors.textMuted,
                              ),
                              value: _requiresPrescription,
                              activeColor: AppColors.accentOrange,
                              onChanged: (val) =>
                                  setState(() => _requiresPrescription = val),
                            ),
                            Divider(color: AppColors.border, height: 16),
                            SwitchListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                'Product Active',
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                'Inactive products are hidden from POS',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              secondary: Icon(
                                Icons.check_circle_outline,
                                color: _isActive
                                    ? AppColors.accentGreen
                                    : AppColors.textMuted,
                              ),
                              value: _isActive,
                              activeColor: AppColors.accentGreen,
                              onChanged: (val) =>
                                  setState(() => _isActive = val),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Cancel',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryBlue,
                      foregroundColor: AppColors.pureWhite,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    onPressed: _handleSubmit,
                    icon: Icon(isEditing ? Icons.save : Icons.add),
                    label: Text(isEditing ? 'Update Product' : 'Add Product'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primaryBlue),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryBlue,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(child: Divider(color: AppColors.border)),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    IconData? icon,
    Widget? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    bool enabled = true,
    int maxLines = 1,
    String? helperText,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      enabled: enabled,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helperText,
        helperStyle: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        prefixIcon: icon != null ? Icon(icon) : null,
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: enabled ? AppColors.cardBackground : AppColors.gray100,
        labelStyle: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.borderGray),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.borderGray),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.primaryBlue, width: 1.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.border),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
      ),
    );
  }

  void _handleSubmit() {
    if (_formKey.currentState?.validate() ?? false) {
      final reorderLevel = _reorderLevelController.text.trim().isEmpty
          ? null
          : int.tryParse(_reorderLevelController.text.trim());

      final costPrice = _costPriceController.text.trim().isEmpty
          ? null
          : double.tryParse(_costPriceController.text.trim());

      final product = ProductModel(
        barcode: _barcodeController.text.trim(),
        name: _nameController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        quantity: int.parse(_quantityController.text.trim()),
        company: _companyController.text.trim(),
        stock: int.parse(_stockController.text.trim()),
        imageUrl: _imageController.text.trim().isEmpty
            ? null
            : _imageController.text.trim(),
        reorderLevel: reorderLevel,
        costPrice: costPrice,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        sku: _skuController.text.trim().isEmpty
            ? null
            : _skuController.text.trim(),
        dosageForm: _selectedDosageForm,
        supplierId: _selectedSupplierId,
        categoryId: _selectedCategoryId,
        requiresPrescription: _requiresPrescription,
        isActive: _isActive,
        createdAt: isEditing ? widget.product!.createdAt : DateTime.now(),
        updatedAt: DateTime.now(),
      );

      widget.onSubmit(product);
      Navigator.pop(context);
    }
  }
}
