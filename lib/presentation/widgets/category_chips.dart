import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/api_constants.dart';
import '../providers/news_provider.dart';

/// Baris kategori horizontal. Perubahan kategori langsung memuat ulang data.
class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<NewsProvider, String>(
      selector: (_, provider) => provider.selectedCategory,
      builder: (context, selected, _) {
        return SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: AppConstants.categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = AppConstants.categories[index];
              final isSelected = category == selected;

              return FilterChip(
                key: Key('category_$category'),
                label: Text(AppConstants.labelFor(category)),
                selected: isSelected,
                onSelected: (_) =>
                    context.read<NewsProvider>().loadNewsByCategory(category),
                avatar: isSelected
                    ? const Icon(Icons.check, size: 16)
                    : const Icon(Icons.tune, size: 16),
              );
            },
          ),
        );
      },
    );
  }
}
