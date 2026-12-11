import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/widgets/toast_helper.dart';
import '../../../inventory/data/models/prescription_model.dart';
import '../../../inventory/presentation/cubits/prescription_cubit.dart';

class CustomerPrescriptionsPage extends StatefulWidget {
  const CustomerPrescriptionsPage({super.key});

  @override
  State<CustomerPrescriptionsPage> createState() =>
      _CustomerPrescriptionsPageState();
}

class _CustomerPrescriptionsPageState extends State<CustomerPrescriptionsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        context.read<PrescriptionCubit>().loadForCustomer(uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final spacing = ResponsiveHelper.getResponsiveSpacing(context, 16);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Padding(
        padding: EdgeInsets.all(spacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Back Button
            Row(
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back, color: AppColors.primaryBlue),
                  onPressed: () => Navigator.pop(context),
                  tooltip: 'Back',
                ),
                Icon(
                  Icons.receipt_long,
                  size: isMobile ? 28 : 32,
                  color: AppColors.primaryBlue,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'My Prescriptions',
                        style: TextStyle(
                          fontSize: isMobile ? 20 : 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Upload and track your prescriptions',
                        style: TextStyle(
                          fontSize: isMobile ? 12 : 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showUploadDialog(context),
                  icon: const Icon(Icons.add),
                  label: Text(isMobile ? 'Upload' : 'Upload Prescription'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryBlue,
                    foregroundColor: AppColors.pureWhite,
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 12 : 20,
                      vertical: isMobile ? 10 : 12,
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: spacing),

            // Info banner
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.infoBackground,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primaryBlue.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: AppColors.primaryBlue,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Upload your doctor\'s prescription to buy prescription-only medicines. '
                      'Our pharmacist will review and approve it, usually within a few minutes.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: spacing),

            // Prescription list
            Expanded(
              child: BlocConsumer<PrescriptionCubit, PrescriptionState>(
                listener: (context, state) {
                  if (state.error != null) {
                    motionSnackBarError(context, state.error!);
                    context.read<PrescriptionCubit>().clearError();
                  }
                },
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.prescriptions.isEmpty) {
                    return _buildEmptyState(context);
                  }
                  return ListView.builder(
                    itemCount: state.prescriptions.length,
                    itemBuilder: (ctx, i) => _buildPrescriptionCard(
                      state.prescriptions[i],
                      isMobile,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 72,
            color: AppColors.textMuted,
          ),
          const SizedBox(height: 20),
          Text(
            'No prescriptions yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Upload a prescription from your doctor to get started.',
            style: TextStyle(fontSize: 14, color: AppColors.textMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: () => _showUploadDialog(context),
            icon: const Icon(Icons.upload_file),
            label: const Text('Upload Prescription'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryBlue,
              foregroundColor: AppColors.pureWhite,
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrescriptionCard(PrescriptionModel p, bool isMobile) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final statusColor = _statusColor(p.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.receipt_long, color: statusColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Prescription #${p.id.substring(0, 8)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        'Dr. ${p.prescribedBy}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildStatusBadge(p.status, statusColor),
              ],
            ),

            const Divider(height: 20),

            // Details
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _chip(
                  Icons.calendar_today,
                  'Issued: ${dateFormat.format(p.prescriptionDate)}',
                ),
                if (p.expiryDate != null)
                  _chip(
                    Icons.event_busy,
                    'Expires: ${dateFormat.format(p.expiryDate!)}',
                    color: p.expiryDate!.isBefore(DateTime.now())
                        ? AppColors.accentRed
                        : null,
                  ),
                _chip(
                  Icons.medication_liquid,
                  '${p.productBarcodes.length} medicine(s)',
                ),
              ],
            ),

            // Status-specific messages
            const SizedBox(height: 12),
            if (p.status == PrescriptionStatus.pending)
              _statusMessage(
                Icons.hourglass_empty,
                'Awaiting pharmacist review. This usually takes a few minutes.',
                AppColors.warning,
              ),
            if (p.status == PrescriptionStatus.approved)
              _statusMessage(
                Icons.check_circle,
                'Approved! You can now purchase prescription medicines with this document.',
                AppColors.accentGreen,
              ),
            if (p.status == PrescriptionStatus.rejected) ...[
              _statusMessage(
                Icons.cancel,
                'Rejected${p.rejectionReason != null ? ': ${p.rejectionReason}' : ''}. Please upload a new valid prescription.',
                AppColors.accentRed,
              ),
            ],
            if (p.status == PrescriptionStatus.expired)
              _statusMessage(
                Icons.timer_off,
                'This prescription has expired. Please get a new prescription from your doctor.',
                AppColors.textMuted,
              ),

            // Document link
            if (p.documentUrl != null) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.attach_file, size: 16),
                label: const Text('View Uploaded Document'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(PrescriptionStatus status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _statusMessage(IconData icon, String message, Color color) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message, style: TextStyle(fontSize: 12, color: color)),
          ),
        ],
      ),
    );
  }

  Widget _chip(IconData icon, String label, {Color? color}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color ?? AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: color ?? AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Color _statusColor(PrescriptionStatus s) {
    switch (s) {
      case PrescriptionStatus.pending:
        return AppColors.warning;
      case PrescriptionStatus.approved:
        return AppColors.accentGreen;
      case PrescriptionStatus.rejected:
        return AppColors.accentRed;
      case PrescriptionStatus.expired:
        return AppColors.textMuted;
    }
  }

  // ── Upload Dialog ────────────────────────────────────────────────────────

  void _showUploadDialog(BuildContext context) {
    final doctorController = TextEditingController();
    final licenseController = TextEditingController();
    final documentUrlController = TextEditingController();
    final notesController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    DateTime selectedDate = DateTime.now();
    DateTime? expiryDate;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final dateFormat = DateFormat('MMM dd, yyyy');
          return AlertDialog(
            title: Row(
              children: [
                Icon(Icons.upload_file, color: AppColors.primaryBlue),
                const SizedBox(width: 8),
                const Text('Upload Prescription'),
              ],
            ),
            content: SizedBox(
              width: 400,
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Doctor info
                      TextFormField(
                        controller: doctorController,
                        decoration: const InputDecoration(
                          labelText: 'Doctor\'s Name *',
                          hintText: 'Dr. John Smith',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Required' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: licenseController,
                        decoration: const InputDecoration(
                          labelText: 'Doctor\'s License No. (optional)',
                          hintText: 'e.g., MED-12345',
                          prefixIcon: Icon(Icons.badge),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Prescription date
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: selectedDate,
                            firstDate: DateTime.now().subtract(
                              const Duration(days: 90),
                            ),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            setDialogState(() => selectedDate = picked);
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Prescription Date *',
                            prefixIcon: Icon(Icons.calendar_today),
                            border: OutlineInputBorder(),
                          ),
                          child: Text(dateFormat.format(selectedDate)),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Expiry date
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate:
                                expiryDate ??
                                DateTime.now().add(const Duration(days: 30)),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(
                              const Duration(days: 365),
                            ),
                          );
                          if (picked != null) {
                            setDialogState(() => expiryDate = picked);
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Prescription Expiry (optional)',
                            prefixIcon: Icon(Icons.event_busy),
                            border: OutlineInputBorder(),
                          ),
                          child: Text(
                            expiryDate != null
                                ? dateFormat.format(expiryDate!)
                                : 'Tap to select',
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Document URL (since Firebase Storage requires extra setup)
                      TextFormField(
                        controller: documentUrlController,
                        decoration: const InputDecoration(
                          labelText: 'Prescription Image URL (optional)',
                          hintText: 'https://... (image link)',
                          prefixIcon: Icon(Icons.link),
                          border: OutlineInputBorder(),
                          helperText:
                              'Paste a link to a photo of your prescription',
                        ),
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: notesController,
                        decoration: const InputDecoration(
                          labelText: 'Notes (optional)',
                          hintText: 'Any additional information',
                          prefixIcon: Icon(Icons.notes),
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 2,
                      ),

                      const SizedBox(height: 12),

                      // Info note
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.warningBackground,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.warning_amber,
                              size: 16,
                              color: AppColors.warning,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Make sure the prescription is legible and from a licensed doctor.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.warning,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton.icon(
                onPressed: () async {
                  if (formKey.currentState?.validate() ?? false) {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user == null) return;

                    final prescription = PrescriptionModel(
                      id: const Uuid().v4(),
                      customerId: user.uid,
                      customerName: user.email?.split('@').first,
                      customerEmail: user.email,
                      prescribedBy: doctorController.text.trim(),
                      doctorLicense: licenseController.text.trim().isEmpty
                          ? null
                          : licenseController.text.trim(),
                      documentUrl: documentUrlController.text.trim().isEmpty
                          ? null
                          : documentUrlController.text.trim(),
                      prescriptionDate: selectedDate,
                      expiryDate: expiryDate,
                      notes: notesController.text.trim().isEmpty
                          ? null
                          : notesController.text.trim(),
                      createdAt: DateTime.now(),
                      updatedAt: DateTime.now(),
                    );

                    Navigator.pop(ctx);

                    await context.read<PrescriptionCubit>().addPrescription(
                      prescription,
                    );

                    if (context.mounted) {
                      motionSnackBarSuccess(
                        context,
                        'Prescription submitted! Awaiting pharmacist review.',
                      );
                    }
                  }
                },
                icon: const Icon(Icons.send),
                label: const Text('Submit'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryBlue,
                  foregroundColor: AppColors.pureWhite,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
