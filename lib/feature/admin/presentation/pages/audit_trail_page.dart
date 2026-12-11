import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/models/audit_log_model.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../cubits/audit_cubit.dart';

class AuditTrailPage extends StatefulWidget {
  const AuditTrailPage({super.key});

  @override
  State<AuditTrailPage> createState() => _AuditTrailPageState();
}

class _AuditTrailPageState extends State<AuditTrailPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuditCubit>().loadLogs();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
            // Header
            Row(
              children: [
                Icon(
                  Icons.history,
                  size: isMobile ? 28 : 32,
                  color: AppColors.primaryBlue,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Audit Trail',
                        style: TextStyle(
                          fontSize: isMobile ? 20 : 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Track all system actions and changes',
                        style: TextStyle(
                          fontSize: isMobile ? 12 : 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.refresh, color: AppColors.primaryBlue),
                  tooltip: 'Refresh',
                  onPressed: () => context.read<AuditCubit>().loadLogs(),
                ),
              ],
            ),

            SizedBox(height: spacing),

            // Search + Filters
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by user, action, resource...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                context.read<AuditCubit>().search('');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: AppColors.surface,
                    ),
                    onChanged: (v) => context.read<AuditCubit>().search(v),
                  ),
                ),
                const SizedBox(width: 8),
                // Resource filter
                BlocBuilder<AuditCubit, AuditState>(
                  builder: (context, state) => PopupMenuButton<AuditResource?>(
                    icon: Icon(
                      Icons.category,
                      color: state.filterResource != null
                          ? AppColors.primaryBlue
                          : AppColors.textSecondary,
                    ),
                    tooltip: 'Filter by Resource',
                    itemBuilder: (ctx) => [
                      const PopupMenuItem(
                        value: null,
                        child: Text('All Resources'),
                      ),
                      ...AuditResource.values.map(
                        (r) => PopupMenuItem(
                          value: r,
                          child: Text(
                            r.name[0].toUpperCase() + r.name.substring(1),
                          ),
                        ),
                      ),
                    ],
                    onSelected: (r) =>
                        context.read<AuditCubit>().filterByResource(r),
                  ),
                ),
                const SizedBox(width: 4),
                // Action filter
                BlocBuilder<AuditCubit, AuditState>(
                  builder: (context, state) => PopupMenuButton<AuditAction?>(
                    icon: Icon(
                      Icons.filter_list,
                      color: state.filterAction != null
                          ? AppColors.primaryBlue
                          : AppColors.textSecondary,
                    ),
                    tooltip: 'Filter by Action',
                    itemBuilder: (ctx) => [
                      const PopupMenuItem(
                        value: null,
                        child: Text('All Actions'),
                      ),
                      ...AuditAction.values.map(
                        (a) => PopupMenuItem(
                          value: a,
                          child: Text(
                            a.name[0].toUpperCase() + a.name.substring(1),
                          ),
                        ),
                      ),
                    ],
                    onSelected: (a) =>
                        context.read<AuditCubit>().filterByAction(a),
                  ),
                ),
              ],
            ),

            SizedBox(height: spacing),

            // Log count
            BlocBuilder<AuditCubit, AuditState>(
              builder: (context, state) => Text(
                '${state.filteredLogs.length} entries',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted),
              ),
            ),

            const SizedBox(height: 8),

            // Logs List
            Expanded(
              child: BlocBuilder<AuditCubit, AuditState>(
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state.filteredLogs.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.history_outlined,
                            size: 64,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No audit logs found',
                            style: TextStyle(
                              fontSize: 18,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Actions will appear here as they are performed.',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: state.filteredLogs.length,
                    itemBuilder: (ctx, i) =>
                        _buildLogEntry(state.filteredLogs[i], isMobile),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogEntry(AuditLogModel log, bool isMobile) {
    final dateFormat = DateFormat('MMM dd, yyyy HH:mm:ss');
    final actionColor = _actionColor(log.action);
    final resourceColor = _resourceColor(log.resource);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: log.success
              ? AppColors.border
              : AppColors.accentRed.withValues(alpha: 0.3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Action badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: actionColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: actionColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    log.actionLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: actionColor,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Resource badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: resourceColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    log.resourceLabel,
                    style: TextStyle(
                      fontSize: 11,
                      color: resourceColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                const Spacer(),
                if (!log.success)
                  Icon(
                    Icons.error_outline,
                    color: AppColors.accentRed,
                    size: 16,
                  ),
                const SizedBox(width: 4),
                Text(
                  dateFormat.format(log.timestamp),
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.person_outline,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  log.userEmail,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.info_outline,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    log.resourceName ?? log.resourceId,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            if (log.errorMessage != null) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.errorBackground,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  log.errorMessage!,
                  style: TextStyle(fontSize: 11, color: AppColors.accentRed),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _actionColor(AuditAction action) {
    switch (action) {
      case AuditAction.create:
        return AppColors.accentGreen;
      case AuditAction.update:
        return AppColors.primaryBlue;
      case AuditAction.delete:
        return AppColors.accentRed;
      case AuditAction.login:
        return AppColors.accentCyan;
      case AuditAction.logout:
        return AppColors.textMuted;
      case AuditAction.approve:
        return AppColors.accentGreen;
      case AuditAction.reject:
        return AppColors.accentRed;
      case AuditAction.view:
        return AppColors.textSecondary;
    }
  }

  Color _resourceColor(AuditResource resource) {
    switch (resource) {
      case AuditResource.user:
        return AppColors.primaryBlue;
      case AuditResource.product:
        return AppColors.accentCyan;
      case AuditResource.invoice:
        return AppColors.accentGreen;
      case AuditResource.returnRequest:
        return AppColors.accentOrange;
      case AuditResource.discount:
        return AppColors.secondaryPurple;
      case AuditResource.batch:
        return AppColors.warning;
      case AuditResource.supplier:
        return AppColors.primaryBlue;
      case AuditResource.category:
        return AppColors.accentCyan;
      case AuditResource.branch:
        return AppColors.accentGreen;
      case AuditResource.prescription:
        return AppColors.accentOrange;
      case AuditResource.commission:
        return AppColors.accentGreen;
      case AuditResource.settings:
        return AppColors.textSecondary;
    }
  }
}
