import 'package:flutter/material.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/app_image.dart';

/// Horizontally scrolling pet type tiles (dog, cat, rabbit...). Selected
/// tiles get the light brand tint and border. Used by the pet form (one
/// backend type) and Filters (several bundled ones). Each tile shows its
/// picture with [labelOf] underneath.
class PetTypePicker<T> extends StatelessWidget {
  final List<T> types;
  final Set<T> selected;
  final ValueChanged<T> onTap;
  final String? Function(T type) imageOf;
  final String Function(T type) labelOf;
  final double size;

  const PetTypePicker({
    super.key,
    required this.types,
    required this.selected,
    required this.onTap,
    required this.imageOf,
    required this.labelOf,
    this.size = 76.48,
  });

  @override
  Widget build(BuildContext context) {
    final tile = size.w;
    return SizedBox(
      height: tile + 2,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: types.length,
        separatorBuilder: (_, __) => SizedBox(width: 12.w),
        itemBuilder: (context, i) {
          final type = types[i];
          final active = selected.contains(type);
          return Semantics(
            button: true,
            selected: active,
            label: labelOf(type),
            child: Pressable(
              onTap: () => onTap(type),
              child: AnimatedContainer(
                duration: AppMotion.fast,
                width: tile,
                height: tile,
                padding: EdgeInsets.fromLTRB(
                  tile * 0.08,
                  tile * 0.12,
                  tile * 0.08,
                  tile * 0.08,
                ),
                decoration: BoxDecoration(
                  color: active ? AppColors.primaryTint : AppColors.white,
                  border: Border.all(
                    color: active ? AppColors.primary : AppColors.fieldBorder,
                  ),
                  borderRadius: BorderRadius.circular(tile * 0.1),
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: AppImage(
                        imageOf(type),
                        fit: BoxFit.contain,
                        fallback: const SizedBox.shrink(),
                      ),
                    ),
                    SizedBox(height: 4.w),
                    Text(
                      labelOf(type),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.roboto(
                        11,
                        weight: active ? FontWeight.w600 : FontWeight.w400,
                        color: active ? AppColors.primary : AppColors.grey700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
