import 'package:flutter/material.dart';
import '../../../data/models/category_model.dart';
import '../../../data/services/category_service.dart';

class CategoriesViewModel extends ChangeNotifier {
  final CategoryService _categoryService = CategoryService.instance;

  List<Category> _categories = [];
  bool _isLoading = true;
  CategoryType _selectedType = CategoryType.expense;
  String? _errorMessage;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  CategoryType get selectedType => _selectedType;
  String? get errorMessage => _errorMessage;

  List<Category> get filteredCategories {
    return _categories.where((c) => c.type == _selectedType).toList();
  }

  Future<void> initialize() async {
    await loadCategories();
  }

  Future<void> loadCategories() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _categoryService.initialize();
      _categories = _categoryService.categories;
    } catch (e) {
      _errorMessage = 'Failed to load categories: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSelectedType(CategoryType type) {
    _selectedType = type;
    notifyListeners();
  }

  Future<bool> addCategory(Category category) async {
    try {
      final success = await _categoryService.addCategory(category);
      if (success) {
        await loadCategories();
      }
      return success;
    } catch (e) {
      _errorMessage = 'Failed to add category: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateCategory(Category category) async {
    try {
      final success = await _categoryService.updateCategory(category);
      if (success) {
        await loadCategories();
      }
      return success;
    } catch (e) {
      _errorMessage = 'Failed to update category: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteCategory(String categoryId) async {
    try {
      final success = await _categoryService.deleteCategory(categoryId);
      if (success) {
        await loadCategories();
      }
      return success;
    } catch (e) {
      _errorMessage = 'Failed to delete category: $e';
      notifyListeners();
      return false;
    }
  }
}

