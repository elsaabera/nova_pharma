import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../pos/data/models/category_model.dart';

/// Data source for category CRUD operations in Firestore
class CategoryDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'categories';

  /// Fetch all categories
  Future<List<Map<String, dynamic>>> fetchCategories() async {
    try {
      AppLogger.database('Fetching categories from Firestore');
      final query = await _firestore.collection(_collection).get();
      AppLogger.database('Fetched ${query.docs.length} categories');

      return query.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e, st) {
      AppLogger.error('Error fetching categories', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Fetch categories by parent (for hierarchical structure)
  Future<List<Map<String, dynamic>>> fetchCategoriesByParent(
    String? parentId,
  ) async {
    try {
      AppLogger.database('Fetching categories with parent: $parentId');

      Query query = _firestore.collection(_collection);

      if (parentId == null) {
        query = query.where('parentCategoryId', isNull: true);
      } else {
        query = query.where('parentCategoryId', isEqualTo: parentId);
      }

      final snapshot = await query.get();
      AppLogger.database('Found ${snapshot.docs.length} categories');

      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e, st) {
      AppLogger.error(
        'Error fetching categories by parent',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }

  /// Fetch single category by ID
  Future<Map<String, dynamic>?> fetchCategoryById(String id) async {
    try {
      AppLogger.database('Fetching category: $id');
      final doc = await _firestore.collection(_collection).doc(id).get();

      if (!doc.exists) {
        AppLogger.warning('Category not found: $id');
        return null;
      }

      final data = doc.data()!;
      data['id'] = doc.id;
      return data;
    } catch (e, st) {
      AppLogger.error('Error fetching category $id', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Add new category
  Future<void> addCategory(CategoryModel category) async {
    try {
      AppLogger.database('Adding category: ${category.name}');
      await _firestore
          .collection(_collection)
          .doc(category.id)
          .set(category.toJson());
      AppLogger.info('✅ Category added: ${category.name}');
    } catch (e, st) {
      AppLogger.error('Error adding category', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Update existing category
  Future<void> updateCategory(String id, Map<String, dynamic> data) async {
    try {
      AppLogger.database('Updating category: $id');
      await _firestore.collection(_collection).doc(id).update(data);
      AppLogger.info('✅ Category updated: $id');
    } catch (e, st) {
      AppLogger.error('Error updating category $id', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Delete category
  Future<void> deleteCategory(String id) async {
    try {
      AppLogger.database('Deleting category: $id');

      // Check if category has subcategories
      final subcategories = await fetchCategoriesByParent(id);
      if (subcategories.isNotEmpty) {
        throw Exception(
          'Cannot delete category with subcategories. Delete subcategories first.',
        );
      }

      // Check if any products use this category
      final products = await _firestore
          .collection('products')
          .where('categoryId', isEqualTo: id)
          .limit(1)
          .get();

      if (products.docs.isNotEmpty) {
        throw Exception(
          'Cannot delete category. ${products.docs.length} products are using this category.',
        );
      }

      await _firestore.collection(_collection).doc(id).delete();
      AppLogger.info('✅ Category deleted: $id');
    } catch (e, st) {
      AppLogger.error('Error deleting category $id', error: e, stackTrace: st);
      rethrow;
    }
  }

  /// Toggle category active status
  Future<void> toggleCategoryStatus(String id, bool isActive) async {
    try {
      AppLogger.database('Toggling category status: $id -> $isActive');
      await _firestore.collection(_collection).doc(id).update({
        'isActive': isActive,
      });
      AppLogger.info('✅ Category status updated: $id');
    } catch (e, st) {
      AppLogger.error(
        'Error toggling category status',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }

  /// Get category hierarchy (parent -> children)
  Future<List<Map<String, dynamic>>> getCategoryHierarchy() async {
    try {
      AppLogger.database('Building category hierarchy');
      final allCategories = await fetchCategories();

      // Get root categories (no parent)
      final rootCategories = allCategories
          .where((cat) => cat['parentCategoryId'] == null)
          .toList();

      // Build hierarchy recursively
      for (var category in rootCategories) {
        category['children'] = _getChildren(category['id'], allCategories);
      }

      return rootCategories;
    } catch (e, st) {
      AppLogger.error(
        'Error building category hierarchy',
        error: e,
        stackTrace: st,
      );
      rethrow;
    }
  }

  /// Helper: Get children recursively
  List<Map<String, dynamic>> _getChildren(
    String parentId,
    List<Map<String, dynamic>> allCategories,
  ) {
    final children = allCategories
        .where((cat) => cat['parentCategoryId'] == parentId)
        .toList();

    for (var child in children) {
      child['children'] = _getChildren(child['id'], allCategories);
    }

    return children;
  }
}
