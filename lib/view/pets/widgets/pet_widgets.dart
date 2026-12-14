import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:pets/core/data/response/pet/pet_model.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/app_icon.dart';
import 'package:pets/util/widgets/app_image.dart';
import 'package:pets/util/widgets/primary_button.dart';

/// The pet's photo, or its type's picture (else a paw) when it has none.
class PetPhoto extends StatelessWidget {
  final PetModel pet;
  final double? width;
  final double? height;

  const PetPhoto(this.pet, {super.key, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    final typeImage = Padding(
      padding: EdgeInsets.all(8.w),
      child: AppImage(
        pet.type.icon,
        fit: BoxFit.contain,
        fallback: Image.asset(AppAssets.petDog, fit: BoxFit.contain),
      ),
    );
    if (pet.image == null) {
      return SizedBox(width: width, height: height, child: typeImage);
    }
    return AppImage(
      pet.image,
      width: width,
      height: height,
      fallback: SizedBox(width: width, height: height, child: typeImage),
    );
  }
}

/// White stadium holding a pet's photo (or a "+" to add one), as on Home.
class PetPill extends StatelessWidget {
  final PetModel? pet;
  final VoidCallback? onTap;

  const PetPill({super.key, this.pet, this.onTap});

  static double get width => 61.85.w;

  static double get height => 76.82.w;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(60.w),
        ),
        alignment: Alignment.center,
        child:
            pet == null
                ? Container(
                  width: 32.w,
                  height: 32.w,
                  alignment: Alignment.center,
                  child: AppIcon(AppAssets.plus, color: AppColors.primary),
                )
                : PetPhoto(pet!, width: width, height: height),
      ),
    );
  }
}

/// Age · Nutrition · Weight · Height, with their icons.
class PetStatsRow extends StatelessWidget {
  final PetModel? pet;

  const PetStatsRow({super.key, this.pet});

  String _number(double? value, String unitKey) =>
      value == null
          ? '-'
          : '${value % 1 == 0 ? value.toInt() : value} ${unitKey.tr()}';

  @override
  Widget build(BuildContext context) {
    final p = pet;
    final stats = [
      (
        AppAssets.cake,
        'pets.stats.age',
        p == null || p.age.isEmpty ? '-' : p.age,
      ),
      (
        AppAssets.nutrition,
        'pets.stats.nutrition',
        p == null || p.nutrition.isEmpty ? '-' : p.nutrition,
      ),
      (
        AppAssets.weight,
        'pets.stats.weight',
        _number(p?.weightKg, 'pets.units.kg'),
      ),
      (
        AppAssets.ruler,
        'pets.stats.height',
        _number(p?.heightCm, 'pets.units.cm'),
      ),
    ];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final (icon, label, value) in stats)
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40.w,
                  height: 40.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12.w),
                  ),
                  child: AppIcon(icon),
                ),
                SizedBox(height: 4.w),
                Text(
                  label.tr(),
                  style: AppTextStyles.inter(
                    10,
                    color: AppColors.secondary,
                    lineHeight: 16,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.inter(
                    12,
                    color: AppColors.statValue,
                    lineHeight: 18,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The card's vertical fade: brand color at the top to white.
LinearGradient petCardGradient({
  required double whiteAt,
  required double primaryAt,
}) {
  // Figma handle positions (0 = top, 1 = bottom) as alignments (-1..1).
  return LinearGradient(
    begin: Alignment(0, primaryAt * 2 - 1),
    end: Alignment(0, whiteAt * 2 - 1),
    colors: const [AppColors.primary, AppColors.white],
  );
}

/// Home's pet card: a gradient card with a rounded tab on the start side
/// holding the selected pet, the other pets (and "+") as pills next to it,
/// the pet's stats and "View Profile". With no pet the tab holds "+" and
/// the button is dimmed.
class HomePetCard extends StatelessWidget {
  final PetModel? selected;
  final List<PetModel> others;
  final ValueChanged<PetModel> onSelect;
  final VoidCallback onAdd;
  final VoidCallback? onViewProfile;

  const HomePetCard({
    super.key,
    required this.selected,
    required this.others,
    required this.onSelect,
    required this.onAdd,
    required this.onViewProfile,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _TabCardPainter(
        rtl: Directionality.of(context) == TextDirection.rtl,
        scale: 1.w,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(0, 12.14.w, 0, 15.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: PetPill.height,
              child: Row(
                children: [
                  SizedBox(
                    width: 85.05.w,
                    child: Center(
                      child:
                          selected == null
                              ? PetPill(onTap: onAdd)
                              : PetPill(pet: selected, onTap: onViewProfile),
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsetsDirectional.only(start: 7.73.w),
                      children: [
                        for (final pet in others) ...[
                          PetPill(pet: pet, onTap: () => onSelect(pet)),
                          SizedBox(width: 19.33.w),
                        ],
                        if (selected != null) PetPill(onTap: onAdd),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.43.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 16.w),
                  SizedBox(
                    height: 19.w,
                    child: Text(
                      selected?.name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.roboto(
                        16,
                        weight: FontWeight.w600,
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                  SizedBox(height: 12.w),
                  PetStatsRow(pet: selected),
                  SizedBox(height: 12.w),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 9.57.w),
                    child: Opacity(
                      opacity: selected == null ? 0.5 : 1,
                      child: PrimaryButton(
                        label: 'pets.view_profile'.tr(),
                        onTap: onViewProfile,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paints Home's card outline: the tab (85 wide, round top) joining the
/// body with a concave curve, the gradient fill and a soft shadow.
class _TabCardPainter extends CustomPainter {
  final bool rtl;
  final double scale;

  _TabCardPainter({required this.rtl, required this.scale});

  Path _path(Size size) {
    final s = scale;
    final w = size.width;
    final h = size.height;
    const bodyTop = 103.358;
    return Path()
      ..moveTo(42.525 * s, 0)
      ..cubicTo(66.011 * s, 0, 85.05 * s, 19.04 * s, 85.05 * s, 42.525 * s)
      ..lineTo(85.05 * s, 67.358 * s)
      ..cubicTo(
        85.05 * s,
        87.24 * s,
        101.168 * s,
        bodyTop * s,
        121.05 * s,
        bodyTop * s,
      )
      ..lineTo(w - 36 * s, bodyTop * s)
      ..cubicTo(w - 16.118 * s, bodyTop * s, w, 119.476 * s, w, 139.358 * s)
      ..lineTo(w, h - 36 * s)
      ..cubicTo(w, h - 16.118 * s, w - 16.118 * s, h, w - 36 * s, h)
      ..lineTo(36 * s, h)
      ..cubicTo(16.118 * s, h, 0, h - 16.118 * s, 0, h - 36 * s)
      ..lineTo(0, 42.525 * s)
      ..cubicTo(0, 19.04 * s, 19.04 * s, 0, 42.525 * s, 0)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    final path = _path(size);
    canvas.drawPath(
      path.shift(Offset(0, 2 * scale)),
      Paint()
        ..color = const Color(0x1A000000)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 2 * scale),
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = petCardGradient(
          whiteAt: 0.6506,
          primaryAt: -0.1287,
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant _TabCardPainter old) =>
      old.rtl != rtl || old.scale != scale;
}

/// My Pets' card: avatar and name on the gradient, the stats and
/// "View Profile".
class PetListCard extends StatelessWidget {
  final PetModel pet;
  final VoidCallback onViewProfile;

  const PetListCard({
    super.key,
    required this.pet,
    required this.onViewProfile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(26.w, 19.64.w, 26.w, 20.w),
      decoration: BoxDecoration(
        gradient: petCardGradient(whiteAt: 0.6144, primaryAt: -0.1215),
        borderRadius: BorderRadius.circular(36.w),
        boxShadow: const [
          BoxShadow(color: Color(0xFFF2F2F2), offset: Offset(0, 1)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 60.w,
                height: 60.w,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.white),
                ),
                child: PetPhoto(pet, width: 60.w, height: 60.w),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  pet.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.roboto(
                    16,
                    weight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.w),
          PetStatsRow(pet: pet),
          SizedBox(height: 12.w),
          PrimaryButton(label: 'pets.view_profile'.tr(), onTap: onViewProfile),
        ],
      ),
    );
  }
}
