import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../services/category_service.dart';

class CategoryDropdownField extends StatelessWidget {
  const CategoryDropdownField({
    super.key,
    required this.value,
    required this.onChanged,
    this.includeValue,
    this.validator,
  });

  final String? value;
  final ValueChanged<String?> onChanged;
  final String? includeValue;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    final service = CategoryService();

    return StreamBuilder<List<String>>(
      stream: service.getActiveCategoryNames(),
      builder: (context, snapshot) {
        final loading =
            snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData;
        final categories = _categoryOptions(snapshot.data);
        final selected = categories.contains(value) ? value : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Danh mục', style: AppTextStyles.labelLarge),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: selected,
              isExpanded: true,
              items: loading
                  ? const []
                  : categories
                        .map(
                          (category) => DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          ),
                        )
                        .toList(),
              onChanged: loading ? null : onChanged,
              validator: validator,
              style: AppTextStyles.bodyLarge,
              decoration: InputDecoration(
                hintText: loading ? 'Đang tải danh mục...' : 'Chọn danh mục',
                hintStyle: AppTextStyles.bodyLarge.copyWith(
                  color: AppColors.textHint,
                ),
                filled: true,
                fillColor: AppColors.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 2,
                  ),
                ),
                errorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.danger),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  List<String> _categoryOptions(List<String>? source) {
    final options = <String>[
      ...(source == null || source.isEmpty
          ? CategoryService.fallbackCategoryNames
          : source),
    ];
    final current = includeValue?.trim();
    if (current != null && current.isNotEmpty && !options.contains(current)) {
      options.add(current);
    }
    return options;
  }
}
