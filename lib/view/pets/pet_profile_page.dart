import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/response/pet/pet_model.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/managment/pets/pets_cubit.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/message_flash.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/widgets/app_icon.dart';
import 'package:pets/util/widgets/confirm_dialog.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/view/pets/add_pet_page.dart';
import 'package:pets/view/pets/widgets/pet_widgets.dart';

/// A pet's photo (with its name in the notch), its details, "Edit" and
/// "Delete". Follows [PetsCubit], so an edit shows up right away; the
/// details are fetched again when the page opens.
class PetProfilePage extends StatefulWidget {
  final PetModel pet;

  const PetProfilePage({super.key, required this.pet});

  @override
  State<PetProfilePage> createState() => _PetProfilePageState();
}

class _PetProfilePageState extends State<PetProfilePage> {
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    context.read<PetsCubit>().refresh(widget.pet.id);
  }

  Future<void> _delete(PetModel pet) async {
    final ok = await showConfirmDialog(
      context,
      title: 'pets.profile.delete_title'.tr(),
      message: 'pets.profile.delete_message'.tr(args: [pet.name]),
      confirmLabel: 'pets.profile.delete'.tr(),
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _deleting = true);
    final result = await context.read<PetsCubit>().delete(pet);
    if (!mounted) return;
    setState(() => _deleting = false);
    if (result.isSuccess) {
      showMessage('pets.profile.deleted'.tr(), value: true);
      Navigator.pop(context);
    } else {
      showMessage(failureMessage(result), value: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocSelector<PetsCubit, PetsState, PetModel>(
      selector:
          (state) =>
              state.pets.where((p) => p.id == widget.pet.id).firstOrNull ??
              widget.pet,
      builder: (context, pet) {
        return PageScaffold(
          title: 'pets.profile.title'.tr(),
          horizontalPadding: 18,
          body: FadeSlideIn(
            offsetY: 16,
            child: Container(
              padding: EdgeInsets.fromLTRB(12.w, 16.w, 12.w, 12.w),
              decoration: BoxDecoration(
                color: AppColors.white,
                border: Border.all(color: const Color(0xFFF2F2F2)),
                borderRadius: BorderRadius.circular(16.w),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _NotchedPhoto(pet: pet),
                  SizedBox(height: 16.w),
                  Row(
                    children: [
                      Expanded(
                        child: _Detail(
                          label: 'pets.form.lineage'.tr(),
                          value: pet.lineage,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: _Detail(
                          label: 'pets.form.gender'.tr(),
                          value: pet.gender?.labelKey.tr() ?? '',
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: _Detail(
                          label: 'pets.stats.age'.tr(),
                          value: pet.age,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.w),
                  _Detail(
                    label: 'pets.stats.weight'.tr(),
                    value:
                        pet.weightKg == null
                            ? ''
                            : '${pet.weightKg! % 1 == 0 ? pet.weightKg!.toInt() : pet.weightKg} ${'pets.units.kg_upper'.tr()}',
                  ),
                  SizedBox(height: 16.w),
                  _EditButton(onTap: () => To(context, AddPetPage(pet: pet))),
                  SizedBox(height: 8.w),
                  Center(
                    child: Pressable(
                      onTap: _deleting ? null : () => _delete(pet),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 8.w,
                        ),
                        child:
                            _deleting
                                ? SizedBox(
                                  width: 18.w,
                                  height: 18.w,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.danger,
                                  ),
                                )
                                : Text(
                                  'pets.profile.delete'.tr(),
                                  style: AppTextStyles.roboto(
                                    14,
                                    color: AppColors.danger,
                                  ),
                                ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The photo with a rounded notch cut at the bottom center, holding the
/// pet's name chip.
class _NotchedPhoto extends StatelessWidget {
  final PetModel pet;

  const _NotchedPhoto({required this.pet});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 334 / 179,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned.fill(
            child: ClipPath(
              clipper: _NotchClipper(),
              child: ColoredBox(
                color: AppColors.background,
                child: PetPhoto(pet),
              ),
            ),
          ),
          Positioned(
            bottom: 2.w,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.w),
              decoration: BoxDecoration(
                color: const Color(0xFFE9E9E9),
                borderRadius: BorderRadius.circular(16.w),
              ),
              child: Text(
                pet.name,
                style: AppTextStyles.roboto(12, color: const Color(0xFF3C3C3C)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The design's "Subtract" shape (334 × 179), scaled to the box.
class _NotchClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final sx = size.width / 334;
    final sy = size.height / 179;
    final path =
        Path()
          ..moveTo(310, 0)
          ..cubicTo(321.314, 0, 326.971, 0, 330.485, 3.515)
          ..cubicTo(334, 7.029, 334, 12.686, 334, 24)
          ..lineTo(334, 147)
          ..cubicTo(334, 162.085, 334, 169.627, 329.313, 174.313)
          ..cubicTo(324.627, 179, 317.085, 179, 302, 179)
          ..lineTo(265.365, 179)
          ..cubicTo(262.38, 179, 260.887, 179, 259.433, 178.729)
          ..cubicTo(253.831, 177.684, 253.157, 177.271, 249.683, 172.754)
          ..cubicTo(248.781, 171.582, 246.461, 167.028, 241.82, 157.92)
          ..cubicTo(239.903, 154.157, 236.843, 151.097, 233.08, 149.18)
          ..cubicTo(228.802, 147, 223.201, 147, 212, 147)
          ..lineTo(123, 147)
          ..cubicTo(111.799, 147, 106.198, 147, 101.92, 149.18)
          ..cubicTo(98.157, 151.097, 95.097, 154.157, 93.18, 157.92)
          ..cubicTo(88.539, 167.028, 86.219, 171.582, 85.317, 172.754)
          ..cubicTo(81.843, 177.271, 81.169, 177.684, 75.567, 178.729)
          ..cubicTo(74.113, 179, 72.62, 179, 69.635, 179)
          ..lineTo(32, 179)
          ..cubicTo(16.915, 179, 9.373, 179, 4.687, 174.313)
          ..cubicTo(0, 169.627, 0, 162.085, 0, 147)
          ..lineTo(0, 24)
          ..cubicTo(0, 12.686, 0, 7.029, 3.515, 3.515)
          ..cubicTo(7.029, 0, 12.686, 0, 24, 0)
          ..close();
    return path.transform(Matrix4.diagonal3Values(sx, sy, 1).storage);
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _Detail extends StatelessWidget {
  final String label;
  final String value;

  const _Detail({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: 50.w),
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.fieldBorder),
        borderRadius: BorderRadius.circular(12.w),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: AppTextStyles.roboto(
              10,
              color: const Color(0xFF6A7287),
              lineHeight: 16,
            ),
          ),
          SizedBox(height: 2.w),
          Text(
            value.isEmpty ? '-' : value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.roboto(12),
          ),
        ],
      ),
    );
  }
}

class _EditButton extends StatelessWidget {
  final VoidCallback onTap;

  const _EditButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        height: 40.w,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.primary),
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon(AppAssets.edit),
            SizedBox(width: 8.w),
            Text(
              'pets.profile.edit'.tr(),
              style: AppTextStyles.roboto(14, color: AppColors.primary),
            ),
          ],
        ),
      ),
    );
  }
}
