import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/category_model.dart';
import '../widgets/category_card.dart';
import '../widgets/category_type_filter.dart';
import '../widgets/add_custom_category_button.dart';
import '../widgets/category_details_bottom_sheet.dart';
import '../dialogs/add_category_dialog.dart';
import '../dialogs/edit_category_dialog.dart';
import '../viewmodels/categories_viewmodel.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<CategoriesViewModel>(
      builder: (context, viewModel, child) {
        final theme = Theme.of(context);
        
        return Scaffold(
          appBar: AppBar(
            title: Text('Categories', style: theme.appBarTheme.titleTextStyle),
            elevation: 0,
            backgroundColor: Colors.transparent,
            actions: [
              IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    border: Border.all(color: theme.colorScheme.outline),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.add,
                    color: theme.colorScheme.onSurface,
                    size: 20,
                  ),
                ),
                onPressed: () {
                  _showAddCategoryDialog(context, viewModel);
                },
              ),
              const SizedBox(width: 16),
            ],
          ),
          body: viewModel.isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Text(
                        'Transaction Categories',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Manage your expense categories for better budgeting and tracking.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Category Type Filter
                      CategoryTypeFilter(
                        selectedType: viewModel.selectedType,
                        onTypeChanged: viewModel.setSelectedType,
                      ),
                      const SizedBox(height: 24),
                      
                      // Categories Grid
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.85,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: viewModel.filteredCategories.length,
                        itemBuilder: (context, index) {
                          final category = viewModel.filteredCategories[index];
                          return CategoryCard(
                            category: category,
                            onTap: () => _showCategoryDetails(context, category, viewModel),
                          );
                        },
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Add Custom Category Button
                      AddCustomCategoryButton(
                        onTap: () => _showAddCategoryDialog(context, viewModel),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  void _showCategoryDetails(BuildContext context, Category category, CategoriesViewModel viewModel) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => CategoryDetailsBottomSheet(
        category: category,
        onEdit: () {
          Navigator.pop(context);
          _showEditCategoryDialog(context, category, viewModel);
        },
        onDelete: () async {
          Navigator.pop(context);
          final success = await viewModel.deleteCategory(category.id);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(success 
                    ? '${category.name} deleted successfully'
                    : 'Cannot delete default category'),
                backgroundColor: success ? AppColors.success : AppColors.error,
              ),
            );
          }
        },
      ),
    );
  }

  void _showAddCategoryDialog(BuildContext context, CategoriesViewModel viewModel) {
    showDialog(
      context: context,
      builder: (context) => AddCategoryDialog(
        onCategoryAdded: (category) async {
          final success = await viewModel.addCategory(category);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(success
                    ? '${category.name} added successfully'
                    : 'Category with this name already exists'),
                backgroundColor: success ? AppColors.success : AppColors.error,
              ),
            );
          }
        },
      ),
    );
  }

  void _showEditCategoryDialog(BuildContext context, Category category, CategoriesViewModel viewModel) {
    showDialog(
      context: context,
      builder: (context) => EditCategoryDialog(
        category: category,
        onCategoryUpdated: (updatedCategory) async {
          final success = await viewModel.updateCategory(updatedCategory);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(success
                    ? '${updatedCategory.name} updated successfully'
                    : 'Category with this name already exists'),
                backgroundColor: success ? AppColors.success : AppColors.error,
              ),
            );
          }
        },
      ),
    );
  }
}
