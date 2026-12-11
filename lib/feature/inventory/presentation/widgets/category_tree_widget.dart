import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../../../pos/data/models/category_model.dart';

/// Widget to display hierarchical category tree
class CategoryTreeWidget extends StatelessWidget {
  final List<Map<String, dynamic>> hierarchy;
  final Function(CategoryModel) onEdit;
  final Function(CategoryModel) onDelete;
  final Function(CategoryModel) onToggleStatus;
  final Function(CategoryModel) onAddSubcategory;

  const CategoryTreeWidget({
    super.key,
    required this.hierarchy,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleStatus,
    required this.onAddSubcategory,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: hierarchy.length,
      itemBuilder: (context, index) {
        return _buildCategoryNode(context, hierarchy[index], 0);
      },
    );
  }

  Widget _buildCategoryNode(
    BuildContext context,
    Map<String, dynamic> node,
    int level,
  ) {
    final category = CategoryModel.fromJson(node);
    final children = node['children'] as List<Map<String, dynamic>>? ?? [];
    final hasChildren = children.isNotEmpty;

    return Column(
      children: [
        _CategoryTile(
          category: category,
          level: level,
          hasChildren: hasChildren,
          onEdit: () => onEdit(category),
          onDelete: () => onDelete(category),
          onToggleStatus: () => onToggleStatus(category),
          onAddSubcategory: () => onAddSubcategory(category),
        ),
        if (hasChildren)
          ...children.map(
            (child) => _buildCategoryNode(context, child, level + 1),
          ),
      ],
    );
  }
}

class _CategoryTile extends StatefulWidget {
  final CategoryModel category;
  final int level;
  final bool hasChildren;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onToggleStatus;
  final VoidCallback onAddSubcategory;

  const _CategoryTile({
    required this.category,
    required this.level,
    required this.hasChildren,
    required this.onEdit,
    required this.onDelete,
    required this.onToggleStatus,
    required this.onAddSubcategory,
  });

  @override
  State<_CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends State<_CategoryTile> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    final indent = widget.level * 24.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Card(
        margin: EdgeInsets.only(left: indent),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: widget.category.isActive
                ? Colors.transparent
                : Colors.red.shade200,
            width: widget.category.isActive ? 0 : 2,
          ),
        ),
        child: InkWell(
          onTap: widget.onEdit,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Expand/Collapse Icon (for parents)
                if (widget.hasChildren)
                  IconButton(
                    icon: Icon(
                      _isExpanded ? Icons.expand_more : Icons.chevron_right,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  )
                else
                  const SizedBox(width: 20),

                const SizedBox(width: 8),

                // Category Icon
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: widget.category.isActive
                        ? _getLevelColor(widget.level).withValues(alpha: 0.1)
                        : Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    widget.hasChildren ? Icons.folder : Icons.category,
                    color: widget.category.isActive
                        ? _getLevelColor(widget.level)
                        : Colors.red,
                    size: 20,
                  ),
                ),

                const SizedBox(width: 12),

                // Category Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.category.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Level Indicator
                          if (widget.level > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'L${widget.level}',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey.shade700,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (widget.category.description != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          widget.category.description!,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),

                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: widget.category.isActive
                        ? Colors.green.shade50
                        : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    widget.category.isActive ? 'Active' : 'Inactive',
                    style: TextStyle(
                      fontSize: 11,
                      color: widget.category.isActive
                          ? Colors.green.shade700
                          : Colors.red.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                // Actions Menu
                PopupMenuButton(
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 20),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'addSub',
                      child: Row(
                        children: [
                          Icon(Icons.add, size: 20),
                          SizedBox(width: 8),
                          Text('Add Subcategory'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'toggle',
                      child: Row(
                        children: [
                          Icon(
                            widget.category.isActive
                                ? Icons.block
                                : Icons.check_circle,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            widget.category.isActive
                                ? 'Deactivate'
                                : 'Activate',
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 20, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) {
                    switch (value) {
                      case 'edit':
                        widget.onEdit();
                        break;
                      case 'addSub':
                        widget.onAddSubcategory();
                        break;
                      case 'toggle':
                        widget.onToggleStatus();
                        break;
                      case 'delete':
                        widget.onDelete();
                        break;
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getLevelColor(int level) {
    final colors = [
      AppColors.primaryBlue,
      Colors.purple,
      Colors.teal,
      Colors.orange,
      Colors.pink,
    ];
    return colors[level % colors.length];
  }
}
