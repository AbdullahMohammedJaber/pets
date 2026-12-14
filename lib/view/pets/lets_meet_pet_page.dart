import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/widgets/app_back_button.dart';
import 'package:pets/util/widgets/primary_button.dart';
import 'package:pets/view/auth/widgets/auth_scaffold.dart';
import 'package:pets/view/auth/widgets/auth_widgets.dart';
import 'package:pets/view/main/main_shell.dart';
import 'package:pets/view/pets/add_pet_page.dart';

/// Right after sign up: invites the user to add a first pet.
class LetsMeetPetPage extends StatelessWidget {
  const LetsMeetPetPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      child: StaggeredColumn(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        offsetY: 16,
        children: [
          if (Navigator.canPop(context)) ...[
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppBackButton(),
            ),
            SizedBox(height: 24.h),
          ],
          AuthTitle(
            title: 'pets.meet.title'.tr(),
            subtitle: 'pets.meet.subtitle'.tr(),
          ),
          SizedBox(height: 36.h),
          PrimaryButton(
            label: 'pets.meet.add'.tr(),
            onTap: () => To(context, const AddPetPage(fromOnboarding: true)),
          ),
          SizedBox(height: 24.h),
          Center(
            child: Pressable(
              onTap: () => toRemoveAll(const MainShell()),
              child: Text(
                'pets.meet.later'.tr(),
                style: AppTextStyles.roboto(
                  16,
                  weight: FontWeight.w600,
                  color: AppColors.secondary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
