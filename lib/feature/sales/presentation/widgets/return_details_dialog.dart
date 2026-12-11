import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/colors.dart';
import '../../data/models/return_model.dart';

class ReturnDetailsDialog extends StatelessWidget {
  final ReturnModel returnItem;

  const ReturnDetailsDialog({super.key, required this.returnItem});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy HH:mm');

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primaryBlue.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.assignment_return,
                    color: AppColors.primaryBlue,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Return Details',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '#${returnItem.id.substring(0, 12)}',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStatusBadge(returnItem.status),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Customer Information
                    _buildSectionTitle('Customer Information'),
                    const SizedBox(height: 12),
                    _buildInfoCard([
                      _buildInfoRow(
                        'Customer',
                        returnItem.customerName ?? 'N/A',
                        Icons.person,
                      ),
                      _buildInfoRow(
                        'Email',
                        returnItem.customerEmail ?? 'N/A',
                        Icons.email,
                      ),
                      _buildInfoRow(
                        'Invoice ID',
                        returnItem.invoiceId,
                        Icons.receipt,
                      ),
                    ]),

                    const SizedBox(height: 20),

                    // Return Information
                    _buildSectionTitle('Return Information'),
                    const SizedBox(height: 12),
                    _buildInfoCard([
                      _buildInfoRow(
                        'Return Date',
                        dateFormat.format(returnItem.returnDate),
                        Icons.calendar_today,
                      ),
                      _buildInfoRow(
                        'Total Amount',
                        'ETB ${returnItem.totalAmount.toStringAsFixed(2)}',
                        Icons.attach_money,
                      ),
                      _buildInfoRow(
                        'Refund Method',
                        returnItem.refundMethod.label,
                        Icons.payment,
                      ),
                      if (returnItem.refundReference != null)
                        _buildInfoRow(
                          'Refund Reference',
                          returnItem.refundReference!,
                          Icons.tag,
                        ),
                      _buildInfoRow('Reason', returnItem.reason, Icons.comment),
                    ]),

                    const SizedBox(height: 20),

                    // Returned Items
                    _buildSectionTitle(
                      'Returned Items (${returnItem.items.length})',
                    ),
                    const SizedBox(height: 12),
                    ...returnItem.items.map((item) => _buildItemCard(item)),

                    const SizedBox(height: 20),

                    // Processing Information
                    if (returnItem.status != ReturnStatus.pending) ...[
                      _buildSectionTitle('Processing Information'),
                      const SizedBox(height: 12),
                      _buildInfoCard([
                        _buildInfoRow(
                          'Status',
                          returnItem.status.label,
                          Icons.info,
                        ),
                        if (returnItem.processedBy != null)
                          _buildInfoRow(
                            'Processed By',
                            returnItem.processedBy!,
                            Icons.person_outline,
                          ),
                        if (returnItem.processedDate != null)
                          _buildInfoRow(
                            'Processed Date',
                            dateFormat.format(returnItem.processedDate!),
                            Icons.access_time,
                          ),
                        if (returnItem.notes != null)
                          _buildInfoRow('Notes', returnItem.notes!, Icons.note),
                      ]),
                      const SizedBox(height: 20),
                    ],

                    // Timeline
                    _buildSectionTitle('Timeline'),
                    const SizedBox(height: 12),
                    _buildTimeline(returnItem, dateFormat),
                  ],
                ),
              ),
            ),

            // Footer Actions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                  // TODO: Add action buttons based on status
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(ReturnStatus status) {
    Color color;
    switch (status) {
      case ReturnStatus.pending:
        color = Colors.orange;
        break;
      case ReturnStatus.approved:
        color = Colors.green;
        break;
      case ReturnStatus.rejected:
        color = Colors.red;
        break;
      case ReturnStatus.completed:
        color = AppColors.primaryBlue;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: AppColors.primaryBlue,
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemCard(ReturnItemModel item) {
    Color reasonColor;
    switch (item.returnReason) {
      case ReturnReason.damaged:
      case ReturnReason.expired:
      case ReturnReason.qualityIssue:
        reasonColor = Colors.red;
        break;
      case ReturnReason.wrongItem:
        reasonColor = Colors.orange;
        break;
      default:
        reasonColor = AppColors.primaryBlue;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.gray100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.inventory_2,
                  size: 20,
                  color: AppColors.primaryBlue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.productName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      'Barcode: ${item.productBarcode}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: item.isRestockable
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item.isRestockable ? 'Restockable' : 'Not Restockable',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: item.isRestockable
                        ? Colors.green.shade700
                        : Colors.red.shade700,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              Expanded(child: _buildItemDetail('Quantity', '${item.quantity}')),
              Expanded(
                child: _buildItemDetail(
                  'Unit Price',
                  'ETB ${item.unitPrice.toStringAsFixed(2)}',
                ),
              ),
              Expanded(
                child: _buildItemDetail(
                  'Total',
                  'ETB ${item.totalPrice.toStringAsFixed(2)}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: reasonColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 16, color: reasonColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Return Reason',
                        style: TextStyle(
                          fontSize: 11,
                          color: reasonColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.returnReason.label,
                        style: TextStyle(
                          fontSize: 13,
                          color: reasonColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (item.returnReasonDetail != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          item.returnReasonDetail!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemDetail(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildTimeline(ReturnModel returnItem, DateFormat dateFormat) {
    final events = <Map<String, dynamic>>[
      {
        'title': 'Return Requested',
        'date': returnItem.returnDate,
        'color': AppColors.primaryBlue,
        'completed': true,
      },
      if (returnItem.processedDate != null)
        {
          'title': returnItem.status == ReturnStatus.approved
              ? 'Return Approved'
              : 'Return Rejected',
          'date': returnItem.processedDate!,
          'color': returnItem.status == ReturnStatus.approved
              ? Colors.green
              : Colors.red,
          'completed': true,
        },
      if (returnItem.status == ReturnStatus.completed)
        {
          'title': 'Refund Completed',
          'date': returnItem.updatedAt,
          'color': AppColors.primaryBlue,
          'completed': true,
        },
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: events.map((event) {
          final isLast = event == events.last;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: event['color'],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check,
                      size: 16,
                      color: AppColors.surface,
                    ),
                  ),
                  if (!isLast)
                    Container(width: 2, height: 40, color: AppColors.border),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event['title'],
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateFormat.format(event['date']),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
