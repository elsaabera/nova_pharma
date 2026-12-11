import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../pos/data/models/batch_model.dart';
import '../cubits/batch_cubit.dart';

class BatchFormDialog extends StatefulWidget {
  final BatchModel? batch;
  final Function(BatchModel) onSubmit;

  const BatchFormDialog({super.key, this.batch, required this.onSubmit});

  @override
  State<BatchFormDialog> createState() => _BatchFormDialogState();
}

class _BatchFormDialogState extends State<BatchFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _productBarcodeController;
  late TextEditingController _batchNumberController;
  late TextEditingController _quantityController;
  late TextEditingController _costPriceController;
  late TextEditingController _notesController;

  DateTime? _manufactureDate;
  DateTime? _expiryDate;
  DateTime? _receivedDate;

  bool get isEditing => widget.batch != null;

  @override
  void initState() {
    super.initState();
    _productBarcodeController = TextEditingController(
      text: widget.batch?.productBarcode ?? '',
    );
    _batchNumberController = TextEditingController(
      text: widget.batch?.batchNumber ?? '',
    );
    _quantityController = TextEditingController(
      text: widget.batch?.quantity.toString() ?? '',
    );
    _costPriceController = TextEditingController(
      text: widget.batch?.costPrice.toStringAsFixed(2) ?? '',
    );
    _notesController = TextEditingController(text: widget.batch?.notes ?? '');

    _manufactureDate = widget.batch?.manufactureDate;
    _expiryDate = widget.batch?.expiryDate;
    _receivedDate = widget.batch?.receivedDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _productBarcodeController.dispose();
    _batchNumberController.dispose();
    _quantityController.dispose();
    _costPriceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      Icon(
                        Icons.inventory_2,
                        size: 28,
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          isEditing ? 'Edit Batch' : 'Add New Batch',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),

                  const Divider(height: 32),

                  // Product Barcode (Required)
                  TextFormField(
                    controller: _productBarcodeController,
                    decoration: const InputDecoration(
                      labelText: 'Product Barcode *',
                      hintText: 'Enter or scan barcode',
                      prefixIcon: Icon(Icons.qr_code),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Product barcode is required';
                      }
                      return null;
                    },
                    enabled: !isEditing, // Can't change product in edit mode
                  ),

                  const SizedBox(height: 16),

                  // Batch Number (Required)
                  TextFormField(
                    controller: _batchNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Batch Number *',
                      hintText: 'e.g., BATCH-2024-001',
                      prefixIcon: Icon(Icons.numbers),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Batch number is required';
                      }
                      return null;
                    },
                    textCapitalization: TextCapitalization.characters,
                  ),

                  const SizedBox(height: 16),

                  // Quantity and Cost Price (Row)
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _quantityController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Quantity *',
                            hintText: '100',
                            prefixIcon: Icon(Icons.inventory),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Required';
                            }
                            final qty = int.tryParse(value);
                            if (qty == null || qty <= 0) {
                              return 'Must be > 0';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _costPriceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d+\.?\d{0,2}'),
                            ),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Cost Price *',
                            hintText: '50.00',
                            prefixIcon: Icon(Icons.attach_money),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Required';
                            }
                            final price = double.tryParse(value);
                            if (price == null || price <= 0) {
                              return 'Must be > 0';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Manufacture Date (Optional)
                  InkWell(
                    onTap: () => _selectManufactureDate(context),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Manufacture Date',
                        hintText: 'Optional',
                        prefixIcon: Icon(Icons.factory),
                        border: OutlineInputBorder(),
                      ),
                      child: Text(
                        _manufactureDate != null
                            ? dateFormat.format(_manufactureDate!)
                            : 'Tap to select',
                        style: TextStyle(
                          color: _manufactureDate != null
                              ? AppColors.black
                              : Colors.grey,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Expiry Date (Required)
                  InkWell(
                    onTap: () => _selectExpiryDate(context),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Expiry Date *',
                        hintText: 'Required',
                        prefixIcon: const Icon(Icons.event_busy),
                        border: const OutlineInputBorder(),
                        errorText:
                            _expiryDate == null && _formKey.currentState != null
                            ? 'Expiry date is required'
                            : null,
                      ),
                      child: Text(
                        _expiryDate != null
                            ? dateFormat.format(_expiryDate!)
                            : 'Tap to select',
                        style: TextStyle(
                          color: _expiryDate != null
                              ? AppColors.black
                              : Colors.grey,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Received Date (Auto-filled for new, editable for existing)
                  InkWell(
                    onTap: () => _selectReceivedDate(context),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Received Date *',
                        prefixIcon: Icon(Icons.download),
                        border: OutlineInputBorder(),
                      ),
                      child: Text(
                        _receivedDate != null
                            ? dateFormat.format(_receivedDate!)
                            : 'Tap to select',
                        style: TextStyle(color: AppColors.black),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Notes (Optional)
                  TextFormField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Notes',
                      hintText: 'Additional information (optional)',
                      prefixIcon: Icon(Icons.notes_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancel'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: _handleSubmit,
                        icon: Icon(isEditing ? Icons.save : Icons.add),
                        label: Text(isEditing ? 'Update' : 'Add Batch'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _selectManufactureDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _manufactureDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _manufactureDate = picked;
      });
    }
  }

  Future<void> _selectExpiryDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? DateTime.now().add(const Duration(days: 365)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 3650)), // 10 years
    );

    if (picked != null) {
      setState(() {
        _expiryDate = picked;
      });
    }
  }

  Future<void> _selectReceivedDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _receivedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _receivedDate = picked;
      });
    }
  }

  void _handleSubmit() {
    if (_expiryDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select expiry date')),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      final cubit = context.read<BatchCubit>();

      final batch = isEditing
          ? widget.batch!.copyWith(
              batchNumber: _batchNumberController.text.trim(),
              manufactureDate: _manufactureDate,
              expiryDate: _expiryDate!,
              quantity: int.parse(_quantityController.text),
              costPrice: double.parse(_costPriceController.text),
              receivedDate: _receivedDate!,
              notes: _notesController.text.trim().isEmpty
                  ? null
                  : _notesController.text.trim(),
            )
          : cubit.createNewBatch(
              productBarcode: _productBarcodeController.text.trim(),
              batchNumber: _batchNumberController.text.trim(),
              expiryDate: _expiryDate!,
              quantity: int.parse(_quantityController.text),
              costPrice: double.parse(_costPriceController.text),
              manufactureDate: _manufactureDate,
              notes: _notesController.text.trim().isEmpty
                  ? null
                  : _notesController.text.trim(),
            );

      widget.onSubmit(batch);
    }
  }
}
