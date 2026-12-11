import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../pos/data/models/category_model.dart';
import '../../data/sources/category_data_source.dart';
import 'category_state.dart';

class CategoryCubit extends Cubit<CategoryState> {
  final CategoryDataSource dataSource;

  CategoryCubit(this.dataSource) : super(CategoryState.initial());

  /// Load all categories
  Future<void> loadCategories() async {
    emit(state.copyWith(isLoading: true));

    try {
      AppLogger.info('Loading categories...');
      final categoriesData = await dataSource.fetchCategories();
      final categories = categoriesData
          .map((data) => CategoryModel.fromJson(data))
          .toList();

      AppLogger.info('✅ Loaded ${categories.length} categories');
      emit(
        state.copyWith(
          categories: categories,
          filteredCategories: categories,
          isLoading: false,
        ),
      );
    } catch (e, st) {
      AppLogger.error('❌ Error loading categories', error: e, stackTrace: st);
      emit(
        state.copyWith(
          categories: [],
          filteredCategories: [],
          isLoading: false,
          error: e.toString(),
        ),
      );
    }
  }

  /// Load category hierarchy
  Future<void> loadCategoryHierarchy() async {
    emit(state.copyWith(isLoading: true));

    try {
      AppLogger.info('Loading category hierarchy...');
      final hierarchy = await dataSource.getCategoryHierarchy();

      AppLogger.info('✅ Built category hierarchy');
      emit(state.copyWith(categoryHierarchy: hierarchy, isLoading: false));
    } catch (e, st) {
      AppLogger.error(
        '❌ Error loading category hierarchy',
        error: e,
        stackTrace: st,
      );
      emit(
        state.copyWith(
          categoryHierarchy: [],
          isLoading: false,
          error: e.toString(),
        ),
      );
    }
  }

  /// Add new category
  Future<void> addCategory(CategoryModel category) async {
    try {
      AppLogger.userAction('Adding category: ${category.name}');

      // Validate parent exists if specified
      if (category.parentCategoryId != null) {
        final parent = await dataSource.fetchCategoryById(
          category.parentCategoryId!,
        );
        if (parent == null) {
          throw Exception('Parent category not found');
        }
      }

      await dataSource.addCategory(category);
      await loadCategories();
      await loadCategoryHierarchy();
      AppLogger.info('✅ Category added successfully');
    } catch (e, st) {
      AppLogger.error('❌ Error adding category', error: e, stackTrace: st);
      emit(state.copyWith(error: e.toString()));
      rethrow;
    }
  }

  /// Update category
  Future<void> updateCategory(CategoryModel category) async {
    try {
      AppLogger.userAction('Updating category: ${category.id}');

      // Prevent circular parent reference
      if (category.parentCategoryId != null) {
        if (category.parentCategoryId == category.id) {
          throw Exception('Category cannot be its own parent');
        }

        // Check if parent would create a circular reference
        if (await _wouldCreateCircularReference(
          category.id,
          category.parentCategoryId!,
        )) {
          throw Exception(
            'Cannot set parent - would create circular reference',
          );
        }
      }

      await dataSource.updateCategory(category.id, category.toJson());
      await loadCategories();
      await loadCategoryHierarchy();
      AppLogger.info('✅ Category updated successfully');
    } catch (e, st) {
      AppLogger.error('❌ Error updating category', error: e, stackTrace: st);
      emit(state.copyWith(error: e.toString()));
      rethrow;
    }
  }

  /// Delete category
  Future<void> deleteCategory(String id) async {
    try {
      AppLogger.userAction('Deleting category: $id');
      await dataSource.deleteCategory(id);
      await loadCategories();
      await loadCategoryHierarchy();
      AppLogger.info('✅ Category deleted successfully');
    } catch (e, st) {
      AppLogger.error('❌ Error deleting category', error: e, stackTrace: st);
      emit(state.copyWith(error: e.toString()));
      rethrow;
    }
  }

  /// Toggle category active status
  Future<void> toggleCategoryStatus(String id, bool isActive) async {
    try {
      AppLogger.userAction('Toggling category status: $id -> $isActive');
      await dataSource.toggleCategoryStatus(id, isActive);
      await loadCategories();
      AppLogger.info('✅ Category status updated');
    } catch (e, st) {
      AppLogger.error(
        '❌ Error toggling category status',
        error: e,
        stackTrace: st,
      );
      emit(state.copyWith(error: e.toString()));
      rethrow;
    }
  }

  /// Search categories
  void searchCategories(String query) {
    AppLogger.debug('Searching categories: $query');

    if (query.isEmpty) {
      emit(
        state.copyWith(searchQuery: '', filteredCategories: state.categories),
      );
      return;
    }

    final filtered = state.categories.where((category) {
      return category.name.toLowerCase().contains(query.toLowerCase()) ||
          (category.description?.toLowerCase().contains(query.toLowerCase()) ??
              false);
    }).toList();

    emit(state.copyWith(searchQuery: query, filteredCategories: filtered));
  }

  /// Get root categories (no parent)
  List<CategoryModel> getRootCategories() {
    return state.categories
        .where((cat) => cat.parentCategoryId == null)
        .toList();
  }

  /// Get subcategories of a parent
  List<CategoryModel> getSubcategories(String parentId) {
    return state.categories
        .where((cat) => cat.parentCategoryId == parentId)
        .toList();
  }

  /// Create a new category with generated ID
  CategoryModel createNewCategory({
    required String name,
    String? description,
    String? parentCategoryId,
  }) {
    return CategoryModel(
      id: const Uuid().v4(),
      name: name,
      description: description,
      parentCategoryId: parentCategoryId,
      isActive: true,
      createdAt: DateTime.now(),
    );
  }

  /// Check if setting a parent would create circular reference
  Future<bool> _wouldCreateCircularReference(
    String categoryId,
    String newParentId,
  ) async {
    // Walk up the parent chain from newParentId
    String? currentId = newParentId;

    while (currentId != null) {
      if (currentId == categoryId) {
        return true; // Circular reference detected
      }

      final category = state.categories.firstWhere(
        (cat) => cat.id == currentId,
        orElse: () =>
            CategoryModel(id: '', name: '', createdAt: DateTime.now()),
      );

      currentId = category.parentCategoryId;
    }

    return false;
  }

  /// Clear error
  void clearError() {
    emit(state.copyWith(error: null));
  }
}
