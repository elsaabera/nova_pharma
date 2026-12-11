import '../../../pos/data/models/category_model.dart';

class CategoryState {
  final List<CategoryModel> categories;
  final List<CategoryModel> filteredCategories;
  final List<Map<String, dynamic>> categoryHierarchy;
  final bool isLoading;
  final String? error;
  final String searchQuery;

  CategoryState({
    required this.categories,
    required this.filteredCategories,
    required this.categoryHierarchy,
    required this.isLoading,
    this.error,
    this.searchQuery = '',
  });

  factory CategoryState.initial() => CategoryState(
    categories: [],
    filteredCategories: [],
    categoryHierarchy: [],
    isLoading: false,
  );

  CategoryState copyWith({
    List<CategoryModel>? categories,
    List<CategoryModel>? filteredCategories,
    List<Map<String, dynamic>>? categoryHierarchy,
    bool? isLoading,
    String? error,
    String? searchQuery,
  }) {
    return CategoryState(
      categories: categories ?? this.categories,
      filteredCategories: filteredCategories ?? this.filteredCategories,
      categoryHierarchy: categoryHierarchy ?? this.categoryHierarchy,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
