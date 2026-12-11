import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/widgets/toast_helper.dart';
import '../../../auth/data/helpers/firebase_helper.dart';
import '../../data/models/discount_model.dart';
import '../cubits/discount_cubit.dart';

class CreateDiscountPage extends StatefulWidget {
  final DiscountModel? discount; // For editing existing discount

  const CreateDiscountPage({super.key, this.discount});

  @override
  State<CreateDiscountPage> createState() => _CreateDiscountPageState();
}

class _CreateDiscountPageState extends State<CreateDiscountPage> {
  int _currentStep = 0;
  bool _isSubmitting = false;

  // Form controllers
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _codeController = TextEditingController();
  final _valueController = TextEditingController();
  final _minPurchaseController = TextEditingController();
  final _minQuantityController = TextEditingController();
  final _maxDiscountController = TextEditingController();
  final _maxUsesPerCustomerController = TextEditingController();
  final _maxTotalUsesController = TextEditingController();
  final _buyQuantityController = TextEditingController();
  final _getQuantityController = TextEditingController();
  final _bundleSizeController = TextEditingController();
  final _bundlePriceController = TextEditingController();

  // Form values
  DiscountType _selectedType = DiscountType.percentage;
  DiscountScope _selectedScope = DiscountScope.cart;
  DateTime _validFrom = DateTime.now();
  DateTime _validTo = DateTime.now().add(const Duration(days: 30));
  bool _isActive = true;
  bool _autoApply = false;
  bool _isStackable = false;
  int _priority = 0;
  List<String> _selectedProducts = [];
  List<String> _selectedCategories = [];

  @override
  void initState() {
    super.initState();
    if (widget.discount != null) {
      _loadExistingDiscount();
    }
  }

  void _loadExistingDiscount() {
    final d = widget.discount!;
    _nameController.text = d.name;
    _descriptionController.text = d.description;
    _codeController.text = d.code ?? '';
    _valueController.text = d.value.toString();
    _selectedType = d.type;
    _selectedScope = d.scope;
    _validFrom = d.validFrom;
    _validTo = d.validTo;
    _isActive = d.isActive;
    _autoApply = d.autoApply;
    _isStackable = d.isStackable;
    _priority = d.priority;
    _selectedProducts = d.applicableProducts;
    _selectedCategories = d.applicableCategories;

    if (d.minPurchaseAmount != null) {
      _minPurchaseController.text = d.minPurchaseAmount.toString();
    }
    if (d.minQuantity != null) {
      _minQuantityController.text = d.minQuantity.toString();
    }
    if (d.maxDiscountAmount != null) {
      _maxDiscountController.text = d.maxDiscountAmount.toString();
    }
    if (d.maxUsesPerCustomer != null) {
      _maxUsesPerCustomerController.text = d.maxUsesPerCustomer.toString();
    }
    if (d.maxTotalUses != null) {
      _maxTotalUsesController.text = d.maxTotalUses.toString();
    }
    if (d.buyQuantity != null) {
      _buyQuantityController.text = d.buyQuantity.toString();
    }
    if (d.getQuantity != null) {
      _getQuantityController.text = d.getQuantity.toString();
    }
    if (d.bundleSize != null) {
      _bundleSizeController.text = d.bundleSize.toString();
    }
    if (d.bundlePrice != null) {
      _bundlePriceController.text = d.bundlePrice.toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _codeController.dispose();
    _valueController.dispose();
    _minPurchaseController.dispose();
    _minQuantityController.dispose();
    _maxDiscountController.dispose();
    _maxUsesPerCustomerController.dispose();
    _maxTotalUsesController.dispose();
    _buyQuantityController.dispose();
    _getQuantityController.dispose();
    _bundleSizeController.dispose();
    _bundlePriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        title: Text(
          widget.discount == null ? 'Create Discount' : 'Edit Discount',
        ),
        elevation: 0,
      ),
      body: Stepper(
        currentStep: _currentStep,
        onStepContinue: _currentStep < 4 ? _nextStep : _submitDiscount,
        onStepCancel: _currentStep > 0
            ? _previousStep
            : () => Navigator.pop(context),
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              children: [
                ElevatedButton(
                  onPressed: _isSubmitting ? null : details.onStepContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 12,
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text(
                          _currentStep == 4 ? 'Create Discount' : 'Continue',
                        ),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: _isSubmitting ? null : details.onStepCancel,
                  child: Text(_currentStep == 0 ? 'Cancel' : 'Back'),
                ),
              ],
            ),
          );
        },
        steps: [
          Step(
            title: const Text('Basic Info'),
            isActive: _currentStep >= 0,
            state: _currentStep > 0 ? StepState.complete : StepState.indexed,
            content: _buildBasicInfoStep(),
          ),
          Step(
            title: const Text('Discount Value'),
            isActive: _currentStep >= 1,
            state: _currentStep > 1 ? StepState.complete : StepState.indexed,
            content: _buildDiscountValueStep(),
          ),
          Step(
            title: const Text('Scope & Products'),
            isActive: _currentStep >= 2,
            state: _currentStep > 2 ? StepState.complete : StepState.indexed,
            content: _buildScopeStep(),
          ),
          Step(
            title: const Text('Rules & Limits'),
            isActive: _currentStep >= 3,
            state: _currentStep > 3 ? StepState.complete : StepState.indexed,
            content: _buildRulesStep(),
          ),
          Step(
            title: const Text('Schedule & Settings'),
            isActive: _currentStep >= 4,
            state: StepState.indexed,
            content: _buildScheduleStep(),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Enter basic information about the discount',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            labelText: 'Discount Name *',
            hintText: 'e.g., Summer Sale',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _descriptionController,
          decoration: InputDecoration(
            labelText: 'Description *',
            hintText: 'Describe what this discount offers',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.white,
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _codeController,
          decoration: InputDecoration(
            labelText: 'Coupon Code (Optional)',
            hintText: 'e.g., SAVE20',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<DiscountType>(
          value: _selectedType,
          decoration: InputDecoration(
            labelText: 'Discount Type *',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.white,
          ),
          items: DiscountType.values.map((type) {
            return DropdownMenuItem(
              value: type,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    type.label,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    type.description,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedType = value!;
            });
          },
        ),
      ],
    );
  }

  Widget _buildDiscountValueStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Configure the discount value for ${_selectedType.label}',
          style: const TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 16),
        if (_selectedType == DiscountType.percentage) ...[
          TextField(
            controller: _valueController,
            decoration: InputDecoration(
              labelText: 'Percentage *',
              hintText: 'e.g., 15',
              suffixText: '%',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            keyboardType: TextInputType.number,
          ),
        ] else if (_selectedType == DiscountType.fixedAmount) ...[
          TextField(
            controller: _valueController,
            decoration: InputDecoration(
              labelText: 'Fixed Amount *',
              hintText: 'e.g., 50',
              prefixText: 'ETB ',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            keyboardType: TextInputType.number,
          ),
        ] else if (_selectedType == DiscountType.bogo) ...[
          const Text(
            'Buy One Get One Free',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _buyQuantityController,
            decoration: InputDecoration(
              labelText: 'Buy Quantity *',
              hintText: '1',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _getQuantityController,
            decoration: InputDecoration(
              labelText: 'Get Quantity Free *',
              hintText: '1',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            keyboardType: TextInputType.number,
          ),
        ] else if (_selectedType == DiscountType.buyXGetY) ...[
          TextField(
            controller: _buyQuantityController,
            decoration: InputDecoration(
              labelText: 'Buy Quantity (X) *',
              hintText: 'e.g., 2',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _getQuantityController,
            decoration: InputDecoration(
              labelText: 'Get Quantity Free (Y) *',
              hintText: 'e.g., 1',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            keyboardType: TextInputType.number,
          ),
        ] else if (_selectedType == DiscountType.bundle) ...[
          TextField(
            controller: _bundleSizeController,
            decoration: InputDecoration(
              labelText: 'Bundle Size *',
              hintText: 'e.g., 3',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bundlePriceController,
            decoration: InputDecoration(
              labelText: 'Bundle Price *',
              hintText: 'e.g., 100',
              prefixText: 'ETB ',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            keyboardType: TextInputType.number,
          ),
        ],
        const SizedBox(height: 16),
        TextField(
          controller: _maxDiscountController,
          decoration: InputDecoration(
            labelText: 'Maximum Discount Amount (Optional)',
            hintText: 'Cap on total discount',
            prefixText: 'ETB ',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.white,
          ),
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }

  Widget _buildScopeStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Define where this discount applies',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<DiscountScope>(
          value: _selectedScope,
          decoration: InputDecoration(
            labelText: 'Discount Scope *',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.white,
          ),
          items: DiscountScope.values.map((scope) {
            return DropdownMenuItem(value: scope, child: Text(scope.label));
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedScope = value!;
            });
          },
        ),
        const SizedBox(height: 16),
        if (_selectedScope == DiscountScope.product) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.infoBackground,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Product Selection',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'This discount will apply to specific products. You can select products after creating the discount.',
                  style: TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 8),
                Text(
                  'Selected products: ${_selectedProducts.length}',
                  style: TextStyle(fontSize: 12, color: AppColors.primaryBlue),
                ),
              ],
            ),
          ),
        ] else if (_selectedScope == DiscountScope.category) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.purple.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Category Selection',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'This discount will apply to entire product categories. You can select categories after creating the discount.',
                  style: TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 8),
                Text(
                  'Selected categories: ${_selectedCategories.length}',
                  style: const TextStyle(fontSize: 12, color: Colors.purple),
                ),
              ],
            ),
          ),
        ] else if (_selectedScope == DiscountScope.cart) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green),
            ),
            child: const Row(
              children: [
                Icon(Icons.shopping_cart, color: Colors.green),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'This discount applies to the entire cart/purchase.',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ] else if (_selectedScope == DiscountScope.customer) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Customer-Specific Discount',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'This discount will be available only to specific customers (VIP/Loyalty program).',
                  style: TextStyle(fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRulesStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Set rules and usage limits',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _minPurchaseController,
          decoration: InputDecoration(
            labelText: 'Minimum Purchase Amount (Optional)',
            hintText: 'e.g., 50',
            prefixText: 'ETB ',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.white,
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _minQuantityController,
          decoration: InputDecoration(
            labelText: 'Minimum Quantity (Optional)',
            hintText: 'e.g., 2',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.white,
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _maxUsesPerCustomerController,
          decoration: InputDecoration(
            labelText: 'Max Uses Per Customer (Optional)',
            hintText: 'e.g., 3',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.white,
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _maxTotalUsesController,
          decoration: InputDecoration(
            labelText: 'Max Total Uses (Optional)',
            hintText: 'e.g., 100',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.white,
          ),
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }

  Widget _buildScheduleStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Set schedule and additional settings',
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 16),
        ListTile(
          title: const Text('Valid From'),
          subtitle: Text(_validFrom.toString().split(' ')[0]),
          trailing: const Icon(Icons.calendar_today),
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: _validFrom,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (date != null) {
              setState(() {
                _validFrom = date;
              });
            }
          },
          tileColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        const SizedBox(height: 12),
        ListTile(
          title: const Text('Valid To'),
          subtitle: Text(_validTo.toString().split(' ')[0]),
          trailing: const Icon(Icons.calendar_today),
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: _validTo,
              firstDate: _validFrom,
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (date != null) {
              setState(() {
                _validTo = date;
              });
            }
          },
          tileColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          title: const Text('Active'),
          subtitle: const Text('Discount is active and can be used'),
          value: _isActive,
          onChanged: (value) {
            setState(() {
              _isActive = value;
            });
          },
          tileColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          title: const Text('Auto-Apply'),
          subtitle: const Text('Automatically apply when eligible'),
          value: _autoApply,
          onChanged: (value) {
            setState(() {
              _autoApply = value;
            });
          },
          tileColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          title: const Text('Stackable'),
          subtitle: const Text('Can combine with other discounts'),
          value: _isStackable,
          onChanged: (value) {
            setState(() {
              _isStackable = value;
            });
          },
          tileColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ],
    );
  }

  void _nextStep() {
    if (_validateCurrentStep()) {
      setState(() {
        _currentStep++;
      });
    }
  }

  void _previousStep() {
    setState(() {
      _currentStep--;
    });
  }

  bool _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        if (_nameController.text.isEmpty) {
          motionSnackBarError(context, 'Please enter discount name');
          return false;
        }
        if (_descriptionController.text.isEmpty) {
          motionSnackBarError(context, 'Please enter description');
          return false;
        }
        return true;

      case 1:
        if (_selectedType == DiscountType.percentage ||
            _selectedType == DiscountType.fixedAmount) {
          if (_valueController.text.isEmpty) {
            motionSnackBarError(context, 'Please enter discount value');
            return false;
          }
        } else if (_selectedType == DiscountType.bogo ||
            _selectedType == DiscountType.buyXGetY) {
          if (_buyQuantityController.text.isEmpty ||
              _getQuantityController.text.isEmpty) {
            motionSnackBarError(context, 'Please enter buy and get quantities');
            return false;
          }
        } else if (_selectedType == DiscountType.bundle) {
          if (_bundleSizeController.text.isEmpty ||
              _bundlePriceController.text.isEmpty) {
            motionSnackBarError(context, 'Please enter bundle size and price');
            return false;
          }
        }
        return true;

      default:
        return true;
    }
  }

  Future<void> _submitDiscount() async {
    if (!_validateCurrentStep()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final currentUser = FirebaseHelper.getCurrentUser();

      // Parse values based on type
      double value = 0.0;
      int? buyQty;
      int? getQty;
      int? bundleSize;
      double? bundlePrice;

      if (_selectedType == DiscountType.percentage ||
          _selectedType == DiscountType.fixedAmount) {
        value = double.parse(_valueController.text);
      } else if (_selectedType == DiscountType.bogo ||
          _selectedType == DiscountType.buyXGetY) {
        buyQty = int.parse(_buyQuantityController.text);
        getQty = int.parse(_getQuantityController.text);
      } else if (_selectedType == DiscountType.bundle) {
        bundleSize = int.parse(_bundleSizeController.text);
        bundlePrice = double.parse(_bundlePriceController.text);
      }

      final discount = DiscountModel(
        id: widget.discount?.id ?? const Uuid().v4(),
        name: _nameController.text,
        description: _descriptionController.text,
        code: _codeController.text.isEmpty ? null : _codeController.text,
        type: _selectedType,
        scope: _selectedScope,
        value: value,
        applicableProducts: _selectedProducts,
        applicableCategories: _selectedCategories,
        minPurchaseAmount: _minPurchaseController.text.isEmpty
            ? null
            : double.parse(_minPurchaseController.text),
        minQuantity: _minQuantityController.text.isEmpty
            ? null
            : int.parse(_minQuantityController.text),
        maxDiscountAmount: _maxDiscountController.text.isEmpty
            ? null
            : double.parse(_maxDiscountController.text),
        maxUsesPerCustomer: _maxUsesPerCustomerController.text.isEmpty
            ? null
            : int.parse(_maxUsesPerCustomerController.text),
        maxTotalUses: _maxTotalUsesController.text.isEmpty
            ? null
            : int.parse(_maxTotalUsesController.text),
        currentUses: widget.discount?.currentUses ?? 0,
        validFrom: _validFrom,
        validTo: _validTo,
        isActive: _isActive,
        autoApply: _autoApply,
        isStackable: _isStackable,
        priority: _priority,
        buyQuantity: buyQty,
        getQuantity: getQty,
        bundleSize: bundleSize,
        bundlePrice: bundlePrice,
        createdBy: widget.discount?.createdBy ?? currentUser?.uid ?? 'unknown',
        createdAt: widget.discount?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
        lastUsedAt: widget.discount?.lastUsedAt,
      );

      if (widget.discount == null) {
        await context.read<DiscountCubit>().addDiscount(discount);
      } else {
        await context.read<DiscountCubit>().updateDiscount(discount);
      }

      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        motionSnackBarSuccess(
          context,
          widget.discount == null
              ? 'Discount created successfully'
              : 'Discount updated successfully',
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        motionSnackBarError(context, 'Failed to save discount: $e');
      }
    }
  }
}
