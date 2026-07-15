import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/filter_constants.dart';
import '../../domain/entities/color_filter_entity.dart';

/// Horizontal, scrollable strip of selectable color filters.
class FilterStrip extends StatelessWidget {
  const FilterStrip({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final ColorFilterEntity selected;
  final ValueChanged<ColorFilterEntity> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: FilterCatalog.all.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (BuildContext context, int index) {
          final ColorFilterEntity filter = FilterCatalog.all[index];
          final bool isSelected = filter.name == selected.name;
          return GestureDetector(
            onTap: () => onSelected(filter),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected ? AppColors.accent : Colors.white24,
                      width: isSelected ? 2.5 : 1,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ColorFiltered(
                    colorFilter: ColorFilter.matrix(filter.matrix),
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: <Color>[
                            Color(0xFF7C4DFF),
                            Color(0xFFFF9800),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  filter.name,
                  style: TextStyle(
                    color: isSelected ? AppColors.accent : Colors.white70,
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
