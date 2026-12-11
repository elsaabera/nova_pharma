import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/responsive/responsive_layout.dart';
import '../../../../core/widgets/toast_helper.dart';
import '../../../pos/data/models/category_model.dart';
import '../cubits/category_cubit.dart';
import '../cubits/category_state.dart';
import '../widgets/category_form_dialog.dart';
import '../widgets/category_tree_widget.dart';

class CategoryManagementPage extends StatefulWidget {
  const CategoryManagementPage({super.key});

  @override
  State<CategoryManagementPage> createState() => _CategoryManagementPageState();
}

class _CategoryManagementPageState extends State<CategoryManagementPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _showTreeView = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryCubit>().loadCategories();
      context.read<CategoryCubit>().loadCategoryHierarchy();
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
                  Icons.category,
                  size: isMobile ? 28 : 32,
                  color: AppColors.primaryBlue,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Category Management',
                        style: TextStyle(
                          fontSize: isMobile ? 20 : 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Organize products in categories',
                        style: TextStyle(
                          fontSize: isMobile ? 12 : 14,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showAddCategoryDialog(context),
                  icon: const Icon(Icons.add),
                  label: Text(isMobile ? 'Add' : 'Add Category'),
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

            // Search and View Toggle
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search categories...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                context.read<CategoryCubit>().searchCategories(
                                  '',
                                );
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: AppColors.surface,
                    ),
                    onChanged: (value) {
                      context.read<CategoryCubit>().searchCategories(value);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                IconButton(
                  onPressed: () {
                    setState(() {
                      _showTreeView = !_showTreeView;
                    });
                  },
                  icon: Icon(
                    _showTreeView ? Icons.view_list : Icons.account_tree,
                  ),
                  tooltip: _showTreeView
                      ? 'Switch to List View'
                      : 'Switch to Tree View',
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    side: BorderSide(color: AppColors.border),
                  ),
                ),
              ],
            ),

            SizedBox(height: spacing),

            // Category List/Tree
            Expanded(
              child: BlocConsumer<CategoryCubit, CategoryState>(
                listener: (context, state) {
                  if (state.error != null) {
                    motionSnackBarError(context, state.error!);
                    context.read<CategoryCubit>().clearError();
                  }
                },
                builder: (context, state) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (_searchController.text.isNotEmpty) {
                    // Show search results as list
                    if (state.filteredCategories.isEmpty) {
                      return _buildEmptyState(context, true);
                    }
                    return _buildCategoryList(context, state, isMobile);
                  }

                  // Show tree or list view
                  if (_showTreeView) {
                    if (state.categoryHierarchy.isEmpty) {
                      return _buildEmptyState(context, false);
                    }
                    return CategoryTreeWidget(
                      hierarchy: state.categoryHierarchy,
                      onEdit: (category) =>
                          _showEditCategoryDialog(context, category),
                      onDelete: (category) =>
                          _deleteCategory(context, category),
                      onToggleStatus: (category) =>
                          _toggleCategoryStatus(context, category),
                      onAddSubcategory: (parentCategory) =>
                          _showAddSubcategoryDialog(context, parentCategory),
                    );
                  } else {
                    if (state.categories.isEmpty) {
                      return _buildEmptyState(context, false);
                    }
                    return _buildCategoryList(context, state, isMobile);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isSearchResult) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.category_outlined, size: 64, color: AppColors.textMuted),
          const SizedBox(height: 16),
          Text(
            isSearchResult
                ? 'No categories match your search'
                : 'No categories yet',
            style: TextStyle(
              fontSize: 18,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isSearchResult
                ? 'Try a different search term'
                : 'Add your first category to organize products',
            style: TextStyle(fontSize: 14, color: AppColors.textMuted),
          ),
          if (!isSearchResult) ...[
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => _showAddCategoryDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Add Category'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoryList(
    BuildContext context,
    CategoryState state,
    bool isMobile,
  ) {
    return ListView.builder(
      itemCount: state.filteredCategories.length,
      itemBuilder: (context, index) {
        final category = state.filteredCategories[index];
        return _buildCategoryCard(context, category, isMobile);
      },
    );
  }

  Widget _buildCategoryCard(
    BuildContext context,
    CategoryModel category,
    bool isMobile,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: category.isActive ? Colors.transparent : Colors.red.shade200,
          width: category.isActive ? 0 : 2,
        ),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: category.isActive
                ? AppColors.primaryBlue.withValues(alpha: 0.1)
                : Colors.red.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.category,
            color: category.isActive ? AppColors.primaryBlue : Colors.red,
            size: 20,
          ),
        ),
        title: Text(
          category.name,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: category.description != null
            ? Text(category.description!)
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: category.isActive
                    ? Colors.green.shade50
                    : Colors.red.shade50,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                category.isActive ? 'Active' : 'Inactive',
                style: TextStyle(
                  fontSize: 11,
                  color: category.isActive
                      ? Colors.green.shade700
                      : Colors.red.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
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
                        category.isActive ? Icons.block : Icons.check_circle,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(category.isActive ? 'Deactivate' : 'Activate'),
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
                    _showEditCategoryDialog(context, category);
                    break;
                  case 'addSub':
                    _showAddSubcategoryDialog(context, category);
                    break;
                  case 'toggle':
                    _toggleCategoryStatus(context, category);
                    break;
                  case 'delete':
                    _deleteCategory(context, category);
                    break;
                }
              },
            ),
          ],
        ),
        onTap: () => _showEditCategoryDialog(context, category),
      ),
    );
  }

  void _showAddCategoryDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => CategoryFormDialog(
        onSubmit: (category) async {
          try {
            await context.read<CategoryCubit>().addCategory(category);
            if (context.mounted) {
              Navigator.pop(dialogContext);
              motionSnackBarSuccess(context, 'Category added successfully');
            }
          } catch (e) {
            if (context.mounted) {
              motionSnackBarError(context, 'Failed to add category: $e');
            }
          }
        },
      ),
    );
  }

  void _showAddSubcategoryDialog(
    BuildContext context,
    CategoryModel parentCategory,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => CategoryFormDialog(
        parentCategory: parentCategory,
        onSubmit: (category) async {
          try {
            await context.read<CategoryCubit>().addCategory(category);
            if (context.mounted) {
              Navigator.pop(dialogContext);
              motionSnackBarSuccess(context, 'Subcategory added successfully');
            }
          } catch (e) {
            if (context.mounted) {
              motionSnackBarError(context, 'Failed to add subcategory: $e');
            }
          }
        },
      ),
    );
  }

  void _showEditCategoryDialog(BuildContext context, CategoryModel category) {
    showDialog(
      context: context,
      builder: (dialogContext) => CategoryFormDialog(
        category: category,
        onSubmit: (updatedCategory) async {
          try {
            await context.read<CategoryCubit>().updateCategory(updatedCategory);
            if (context.mounted) {
              Navigator.pop(dialogContext);
              motionSnackBarSuccess(context, 'Category updated successfully');
            }
          } catch (e) {
            if (context.mounted) {
              motionSnackBarError(context, 'Failed to update category: $e');
            }
          }
        },
      ),
    );
  }

  void _toggleCategoryStatus(
    BuildContext context,
    CategoryModel category,
  ) async {
    try {
      await context.read<CategoryCubit>().toggleCategoryStatus(
        category.id,
        !category.isActive,
      );
      if (context.mounted) {
        motionSnackBarSuccess(
          context,
          category.isActive ? 'Category deactivated' : 'Category activated',
        );
      }
    } catch (e) {
      if (context.mounted) {
        motionSnackBarError(context, 'Failed to update status: $e');
      }
    }
  }

  void _deleteCategory(BuildContext context, CategoryModel category) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text(
          'Are you sure you want to delete "${category.name}"?\n\n'
          'This will fail if:\n'
          '• Category has subcategories\n'
          '• Products are using this category',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await context.read<CategoryCubit>().deleteCategory(category.id);
                if (context.mounted) {
                  Navigator.pop(dialogContext);
                  motionSnackBarSuccess(context, 'Category deleted');
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(dialogContext);
                  motionSnackBarError(context, e.toString());
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
