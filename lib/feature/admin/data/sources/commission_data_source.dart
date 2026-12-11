import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/utils/app_logger.dart';
import '../models/commission_model.dart';

class CommissionDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection('commissions');

  /// Fetch all commissions (admin view)
  Future<List<CommissionModel>> fetchAllCommissions() async {
    try {
      AppLogger.database('Fetching all commissions');
      final snapshot = await _col
          .orderBy('periodYear', descending: true)
          .orderBy('periodMonth', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return CommissionModel.fromJson(data);
      }).toList();
    } catch (e, st) {
      AppLogger.error('Error fetching commissions', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Fetch commissions for a specific employee
  Future<List<CommissionModel>> fetchForEmployee(String employeeId) async {
    try {
      AppLogger.database('Fetching commissions for employee: $employeeId');
      final snapshot = await _col
          .where('employeeId', isEqualTo: employeeId)
          .get();

      final results =
          snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return CommissionModel.fromJson(data);
          }).toList()..sort((a, b) {
            final yearCompare = b.periodYear.compareTo(a.periodYear);
            if (yearCompare != 0) return yearCompare;
            return b.periodMonth.compareTo(a.periodMonth);
          });
      return results;
    } catch (e, st) {
      AppLogger.error(
        'Error fetching employee commissions',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }

  /// Fetch commissions for a specific period
  Future<List<CommissionModel>> fetchForPeriod(int month, int year) async {
    try {
      AppLogger.database('Fetching commissions for $month/$year');
      final snapshot = await _col
          .where('periodMonth', isEqualTo: month)
          .where('periodYear', isEqualTo: year)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return CommissionModel.fromJson(data);
      }).toList();
    } catch (e, st) {
      AppLogger.error(
        'Error fetching period commissions',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }

  /// Save a commission record
  Future<void> saveCommission(CommissionModel commission) async {
    try {
      AppLogger.database('Saving commission: ${commission.id}');
      await _col.doc(commission.id).set(commission.toJson());
      AppLogger.info('✅ Commission saved: ${commission.id}');
    } catch (e, st) {
      AppLogger.error('Error saving commission', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Update commission status
  Future<void> updateStatus(
    String id,
    CommissionStatus status, {
    String? actionBy,
    String? notes,
  }) async {
    try {
      AppLogger.database('Updating commission status: $id -> ${status.name}');
      final updates = <String, dynamic>{
        'status': status.name,
        'updatedAt': DateTime.now().toIso8601String(),
      };
      if (notes != null) updates['notes'] = notes;

      if (status == CommissionStatus.approved && actionBy != null) {
        updates['approvedBy'] = actionBy;
        updates['approvedAt'] = DateTime.now().toIso8601String();
      } else if (status == CommissionStatus.paid && actionBy != null) {
        updates['paidBy'] = actionBy;
        updates['paidAt'] = DateTime.now().toIso8601String();
      }

      await _col.doc(id).update(updates);
      AppLogger.info('✅ Commission status updated: $id');
    } catch (e, st) {
      AppLogger.error(
        'Error updating commission status',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }

  /// Delete a commission record
  Future<void> deleteCommission(String id) async {
    try {
      await _col.doc(id).delete();
      AppLogger.info('✅ Commission deleted: $id');
    } catch (e, st) {
      AppLogger.error('Error deleting commission', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Calculate and save commissions for all employees for a given period.
  /// Uses invoices with employeeId to aggregate sales.
  Future<List<CommissionModel>> calculateCommissionsForPeriod(
    int month,
    int year,
    Map<String, double> employeeCommissionRates, // employeeId -> rate
  ) async {
    try {
      AppLogger.info('Calculating commissions for $month/$year');

      // Fetch invoices for the period (filter in memory)
      final invoicesSnapshot = await _firestore.collection('invoices').get();

      // Group invoices by employeeId for the given month/year
      final Map<String, List<Map<String, dynamic>>> employeeInvoices = {};

      for (final doc in invoicesSnapshot.docs) {
        final data = doc.data();
        final dateStr = data['date'] as String?;
        if (dateStr == null) continue;

        final date = DateTime.tryParse(dateStr);
        if (date == null) continue;
        if (date.month != month || date.year != year) continue;

        final employeeId = data['employeeId'] as String?;
        if (employeeId == null || employeeId.isEmpty) continue;

        employeeInvoices.putIfAbsent(employeeId, () => []);
        employeeInvoices[employeeId]!.add(data);
      }

      // Build commission records
      final commissions = <CommissionModel>[];

      for (final entry in employeeInvoices.entries) {
        final employeeId = entry.key;
        final invoices = entry.value;

        final totalSales = invoices.fold<double>(
          0,
          (sum, inv) => sum + ((inv['total'] as num?)?.toDouble() ?? 0.0),
        );

        final rate = employeeCommissionRates[employeeId] ?? 0.0;
        final amount = totalSales * rate / 100;

        // Get employee email from first invoice
        final employeeEmail =
            invoices.first['employeeName'] as String? ??
            invoices.first['employeeId'] as String? ??
            'Unknown';

        final id = '${employeeId}_${month}_$year';

        final commission = CommissionModel(
          id: id,
          employeeId: employeeId,
          employeeEmail: employeeEmail,
          periodMonth: month,
          periodYear: year,
          totalSales: totalSales,
          commissionRate: rate,
          commissionAmount: amount,
          invoiceCount: invoices.length,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        commissions.add(commission);
        await saveCommission(commission);
      }

      AppLogger.info(
        '✅ Calculated ${commissions.length} commission records for $month/$year',
      );
      return commissions;
    } catch (e, st) {
      AppLogger.error(
        'Error calculating commissions',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }
}
