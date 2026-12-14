import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/widgets/state_views.dart';
import 'package:pets/view/auth/widgets/auth_scaffold.dart';

/// Full-screen outcome: an emblem, a title and what to do next — "Password
/// updated", "Pet added", "Booked successfully", "Something went wrong".
class ResultPage extends StatelessWidget {
  final String image;
  final String title;
  final String actionLabel;
  final VoidCallback onAction;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  /// Whether the system back gesture may leave the page.
  final bool canPop;

  const ResultPage({
    super.key,
    required this.image,
    required this.title,
    required this.actionLabel,
    required this.onAction,
    this.secondaryLabel,
    this.onSecondary,
    this.canPop = false,
  });

  /// The "Something went wrong · Retry" screen.
  factory ResultPage.error({required VoidCallback onRetry, String? title}) =>
      ResultPage(
        image: AppAssets.errorEmblem,
        title: title ?? 'general.something_wrong'.tr(),
        actionLabel: 'general.retry'.tr(),
        onAction: onRetry,
        canPop: true,
      );

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: canPop,
      child: AuthScaffold(
        centered: true,
        horizontalPadding: 26,
        child: EmptyView(
          image: image,
          imageSize: 250,
          title: title,
          actionLabel: actionLabel,
          onAction: onAction,
          secondaryLabel: secondaryLabel,
          onSecondary: onSecondary,
        ),
      ),
    );
  }
}
