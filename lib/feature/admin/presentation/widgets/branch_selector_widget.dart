import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/services/branch_service.dart';
import '../../data/models/branch_model.dart';

/// Branch selector dropdown shown in the header.
/// Admins can switch between branches or view all.
/// Staff see their assigned branch (read-only).
class BranchSelectorWidget extends StatefulWidget {
  const BranchSelectorWidget({super.key});

  @override
  State<BranchSelectorWidget> createState() => _BranchSelectorWidgetState();
}

class _BranchSelectorWidgetState extends State<BranchSelectorWidget> {
  final BranchService _branchService = BranchService();

  @override
  void initState() {
    super.initState();
    _branchService.addListener(_onBranchChanged);
  }

  @override
  void dispose() {
    _branchService.removeListener(_onBranchChanged);
    super.dispose();
  }

  void _onBranchChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final currentBranch = _branchService.currentBranch;
    final isAdmin = _branchService.isAdmin;
    final branches = _branchService.availableBranches;

    // If no branches configured, show nothing
    if (branches.isEmpty) return const SizedBox.shrink();

    final label = currentBranch?.name ?? 'All Branches';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryBlue.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primaryBlue.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.store, size: 16, color: AppColors.primaryBlue),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryBlue,
            ),
          ),
          if (isAdmin) ...[
            const SizedBox(width: 4),
            GestureDetector(
              onTap: () => _showBranchPicker(context, branches, currentBranch),
              child: Icon(
                Icons.arrow_drop_down,
                size: 18,
                color: AppColors.primaryBlue,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showBranchPicker(
    BuildContext context,
    List<BranchModel> branches,
    BranchModel? current,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.store, color: AppColors.primaryBlue),
            const SizedBox(width: 8),
            const Text('Select Branch'),
          ],
        ),
        content: SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // "All Branches" option
              ListTile(
                leading: Icon(
                  Icons.all_inclusive,
                  color: current == null
                      ? AppColors.primaryBlue
                      : AppColors.textSecondary,
                ),
                title: const Text('All Branches'),
                subtitle: const Text('View data across all locations'),
                selected: current == null,
                selectedTileColor: AppColors.primaryBlue.withValues(
                  alpha: 0.08,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                onTap: () {
                  _branchService.clearBranchFilter();
                  Navigator.pop(ctx);
                },
              ),
              const Divider(),
              // Individual branches
              ...branches.map(
                (branch) => ListTile(
                  leading: Icon(
                    Icons.store,
                    color: current?.id == branch.id
                        ? AppColors.primaryBlue
                        : AppColors.textSecondary,
                  ),
                  title: Text(branch.name),
                  subtitle: branch.address != null
                      ? Text(
                          branch.address!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      : null,
                  trailing: branch.isActive
                      ? null
                      : Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.errorBackground,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            'Inactive',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppColors.accentRed,
                            ),
                          ),
                        ),
                  selected: current?.id == branch.id,
                  selectedTileColor: AppColors.primaryBlue.withValues(
                    alpha: 0.08,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  onTap: branch.isActive
                      ? () {
                          _branchService.switchBranch(branch);
                          Navigator.pop(ctx);
                        }
                      : null,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
