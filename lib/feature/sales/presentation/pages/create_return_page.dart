import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/widgets/toast_helper.dart';
import '../../../auth/data/helpers/firebase_helper.dart';
import '../../../pos/data/models/invoice_model.dart';
import '../../../pos/presentation/cubits/invoice_cubit.dart';
import '../../../pos/presentation/cubits/invoice_state.dart';
import '../../data/models/return_model.dart';
import '../cubits/return_cubit.dart';

class CreateReturnPage extends StatefulWidget {
  const CreateReturnPage({super.key});

  @override
  State<CreateReturnPage> createState() => _CreateReturnPageState();
}

class _CreateReturnPageState extends State<CreateReturnPage> {
  InvoiceModel? _selectedInvoice;
  final Map<int, bool> _selectedItems = {}; // index -> selected
  final Map<int, int> _returnQuantities = {}; // index -> quantity
  final Map<int, ReturnReason> _returnReasons = {}; // index -> reason
  final Map<int, String?> _returnReasonDetails = {}; // index -> detail
  final Map<int, bool> _restockable = {}; // index -> restockable
  final _reasonController = TextEditingController();
  RefundMethod _selectedRefundMethod = RefundMethod.cash;
  final _notesController = TextEditingController();
  bool _isSubmitting = false; // Track submission state

  @override
  void initState() {
    super.initState();
    // Load invoices
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InvoiceCubit>().initializeInvoices();
    });
  }

  @override
  void dispose() {
    _reasonController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final spacing = ResponsiveHelper.getResponsiveSpacing(context, 16);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.pureWhite,
        title: const Text('Create Return'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(spacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Step 1: Select Invoice
            _buildSectionCard(
              '1. Select Invoice',
              Icons.receipt_long,
              _buildInvoiceSelection(isMobile),
            ),

            if (_selectedInvoice != null) ...[
              SizedBox(height: spacing),

              // Step 2: Select Items
              _buildSectionCard(
                '2. Select Items to Return',
                Icons.inventory_2,
                _buildItemSelection(isMobile),
              ),

              SizedBox(height: spacing),

              // Step 3: Return Details
              _buildSectionCard(
                '3. Return Details',
                Icons.info_outline,
                _buildReturnDetails(isMobile),
              ),

              SizedBox(height: spacing),

              // Step 4: Refund Method
              _buildSectionCard(
                '4. Refund Method',
                Icons.payment,
                _buildRefundMethod(isMobile),
              ),

              SizedBox(height: spacing * 2),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: (_canSubmit() && !_isSubmitting)
                      ? _submitReturn
                      : null,
                  icon: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.pureWhite,
                            ),
                          ),
                        )
                      : const Icon(Icons.check),
                  label: Text(
                    _isSubmitting
                        ? 'Submitting...'
                        : (isMobile
                              ? 'Submit Return'
                              : 'Submit Return Request'),
                    style: const TextStyle(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: AppColors.pureWhite,
                    padding: EdgeInsets.symmetric(vertical: isMobile ? 14 : 16),
                    disabledBackgroundColor: AppColors.gray300,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, IconData icon, Widget content) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: AppColors.primaryBlue, size: 24),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            content,
          ],
        ),
      ),
    );
  }

  Widget _buildInvoiceSelection(bool isMobile) {
    return BlocBuilder<InvoiceCubit, InvoiceState>(
      builder: (context, state) {
        final invoices = state.filteredInvoices;

        if (invoices.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Text('No invoices available'),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select the invoice for this return:',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<InvoiceModel>(
              value: _selectedInvoice,
              decoration: InputDecoration(
                labelText: 'Invoice',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: AppColors.surface,
              ),
              items: invoices.take(50).map((invoice) {
                return DropdownMenuItem(
                  value: invoice,
                  child: Text(
                    '${invoice.id.substring(0, 12)}... - ETB ${invoice.total.toStringAsFixed(2)} (${invoice.products.length} items)',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: (invoice) {
                setState(() {
                  _selectedInvoice = invoice;
                  // Reset selections
                  _selectedItems.clear();
                  _returnQuantities.clear();
                  _returnReasons.clear();
                  _returnReasonDetails.clear();
                  _restockable.clear();
                });
              },
            ),
            if (_selectedInvoice != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.infoBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildInfoRow('Invoice ID', _selectedInvoice!.id),
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      'Date',
                      '${_selectedInvoice!.date.day}/${_selectedInvoice!.date.month}/${_selectedInvoice!.date.year}',
                    ),
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      'Customer',
                      _selectedInvoice!.customerName ?? 'Walk-in Customer',
                    ),
                    const SizedBox(height: 8),
                    _buildInfoRow(
                      'Total',
                      'ETB ${_selectedInvoice!.total.toStringAsFixed(2)}',
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildItemSelection(bool isMobile) {
    if (_selectedInvoice == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select items to return and specify quantities:',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        ...List.generate(_selectedInvoice!.products.length, (index) {
          final product = _selectedInvoice!.products[index];
          final isSelected = _selectedItems[index] ?? false;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            color: isSelected ? AppColors.successBackground : AppColors.surface,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Checkbox(
                        value: isSelected,
                        onChanged: (value) {
                          setState(() {
                            _selectedItems[index] = value ?? false;
                            if (value == true) {
                              _returnQuantities[index] = 1;
                              _returnReasons[index] =
                                  ReturnReason.customerRequest;
                              _restockable[index] = true;
                            } else {
                              _returnQuantities.remove(index);
                              _returnReasons.remove(index);
                              _returnReasonDetails.remove(index);
                              _restockable.remove(index);
                            }
                          });
                        },
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Barcode: ${product.barcode}',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Price: ETB ${product.price.toStringAsFixed(2)} × ${product.quantity}',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (isSelected) ...[
                    const Divider(),
                    // Quantity Selector
                    Row(
                      children: [
                        const Text('Quantity:', style: TextStyle(fontSize: 13)),
                        const SizedBox(width: 12),
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: () {
                            setState(() {
                              final current = _returnQuantities[index] ?? 1;
                              if (current > 1) {
                                _returnQuantities[index] = current - 1;
                              }
                            });
                          },
                        ),
                        Text(
                          '${_returnQuantities[index] ?? 1}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          onPressed: () {
                            setState(() {
                              final current = _returnQuantities[index] ?? 1;
                              if (current < product.quantity) {
                                _returnQuantities[index] = current + 1;
                              }
                            });
                          },
                        ),
                        Text(
                          '/ ${product.quantity}',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Return Reason
                    DropdownButtonFormField<ReturnReason>(
                      value: _returnReasons[index],
                      decoration: const InputDecoration(
                        labelText: 'Return Reason',
                        isDense: true,
                        border: OutlineInputBorder(),
                      ),
                      items: ReturnReason.values.map((reason) {
                        return DropdownMenuItem(
                          value: reason,
                          child: Text(reason.label),
                        );
                      }).toList(),
                      onChanged: (reason) {
                        setState(() {
                          _returnReasons[index] = reason!;
                          // Auto-set restockable based on reason
                          _restockable[index] =
                              reason != ReturnReason.damaged &&
                              reason != ReturnReason.expired &&
                              reason != ReturnReason.qualityIssue;
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    // Restockable Checkbox
                    CheckboxListTile(
                      title: const Text(
                        'Item is restockable',
                        style: TextStyle(fontSize: 13),
                      ),
                      value: _restockable[index] ?? true,
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      onChanged: (value) {
                        setState(() {
                          _restockable[index] = value ?? true;
                        });
                      },
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildReturnDetails(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Provide overall reason for return:',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _reasonController,
          decoration: InputDecoration(
            labelText: 'Return Reason',
            hintText:
                'E.g., Customer dissatisfaction, product quality issue...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: AppColors.surface,
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _notesController,
          decoration: InputDecoration(
            labelText: 'Additional Notes (Optional)',
            hintText: 'Any additional information...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: AppColors.surface,
          ),
          maxLines: 2,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.infoBackground,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.primaryBlue, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Total Return Amount: ETB ${_calculateTotalReturn().toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRefundMethod(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select refund method:',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),
        ...RefundMethod.values.map((method) {
          return RadioListTile<RefundMethod>(
            title: Text(method.label),
            subtitle: Text(_getRefundMethodDescription(method)),
            value: method,
            groupValue: _selectedRefundMethod,
            onChanged: (value) {
              setState(() {
                _selectedRefundMethod = value!;
              });
            },
          );
        }),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  String _getRefundMethodDescription(RefundMethod method) {
    switch (method) {
      case RefundMethod.cash:
        return 'Immediate cash refund';
      case RefundMethod.card:
        return 'Refund to original card';
      case RefundMethod.mobileTransfer:
        return 'Mobile money transfer';
      case RefundMethod.storeCredit:
        return 'Store credit for future purchase';
    }
  }

  double _calculateTotalReturn() {
    if (_selectedInvoice == null) return 0.0;

    double total = 0.0;
    _selectedItems.forEach((index, selected) {
      if (selected) {
        final product = _selectedInvoice!.products[index];
        final quantity = _returnQuantities[index] ?? 1;
        total += product.price * quantity;
      }
    });

    return total;
  }

  bool _canSubmit() {
    final hasInvoice = _selectedInvoice != null;
    final hasSelectedItems = _selectedItems.values.any((selected) => selected);
    final hasReason = _reasonController.text.isNotEmpty;
    return hasInvoice && hasSelectedItems && hasReason;
  }

  Future<void> _submitReturn() async {
    if (!_canSubmit() || _isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      final returnItems = <ReturnItemModel>[];
      _selectedItems.forEach((index, selected) {
        if (selected) {
          final product = _selectedInvoice!.products[index];
          final quantity = _returnQuantities[index] ?? 1;
          returnItems.add(
            ReturnItemModel(
              productBarcode: product.barcode,
              productName: product.name,
              quantity: quantity,
              unitPrice: product.price,
              totalPrice: product.price * quantity,
              batchNumber: null,
              returnReason:
                  _returnReasons[index] ?? ReturnReason.customerRequest,
              returnReasonDetail: _returnReasonDetails[index],
              isRestockable: _restockable[index] ?? true,
            ),
          );
        }
      });

      final currentUser = FirebaseHelper.getCurrentUser();

      final returnModel = ReturnModel(
        id: const Uuid().v4(),
        invoiceId: _selectedInvoice!.id,
        customerId: _selectedInvoice!.customerId ?? 'walk-in',
        customerName: _selectedInvoice!.customerName,
        customerEmail: null,
        items: returnItems,
        totalAmount: _calculateTotalReturn(),
        reason: _reasonController.text,
        requestedBy: currentUser?.uid ?? 'unknown',
        returnDate: DateTime.now(),
        refundMethod: _selectedRefundMethod,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      AppLogger.info('Submitting return: ${returnModel.id}');
      await context.read<ReturnCubit>().addReturn(returnModel);

      if (mounted) {
        setState(() => _isSubmitting = false);
        motionSnackBarSuccess(context, 'Return request submitted successfully');
        Navigator.pop(context);
      }
    } catch (e, stackTrace) {
      AppLogger.error(
        'Failed to submit return',
        error: e,
        stackTrace: stackTrace,
      );
      if (mounted) {
        setState(() => _isSubmitting = false);
        motionSnackBarError(context, 'Failed to submit return: $e');
      }
    }
  }
}
