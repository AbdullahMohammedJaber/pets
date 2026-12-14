import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/route.dart';
import 'package:pets/view/auth/login_page.dart';
import 'package:pets/view/common/result_page.dart';

class PasswordUpdatedPage extends StatelessWidget {
  const PasswordUpdatedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ResultPage(
      image: AppAssets.successEmblem,
      title: 'auth.password_updated.title'.tr(),
      actionLabel: 'auth.password_updated.continue'.tr(),
      onAction: () => toRemoveAll(const LoginPage()),
    );
  }
}
