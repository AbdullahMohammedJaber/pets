import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/core/user_case_state/user_case_state.dart';
import 'package:pets/managment/auth/end_session.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/message_flash.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/app_card.dart';
import 'package:pets/util/widgets/app_text_field.dart';
import 'package:pets/util/widgets/confirm_dialog.dart';
import 'package:pets/util/widgets/page_scaffold.dart';

/// Permanently deletes the account (`DELETE Auth/delete-account`): what's
/// lost, the password to confirm it, then one last "are you sure?".
class DeleteAccountPage extends StatelessWidget {
  const DeleteAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => ActionCubit(), child: const _View());
  }
}

class _View extends StatefulWidget {
  const _View();

  @override
  State<_View> createState() => _ViewState();
}

class _ViewState extends State<_View> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final password = _password.text;
    if (password.isEmpty) {
      showMessage('auth.validation.password'.tr(), value: false);
      return;
    }
    final ok = await showConfirmDialog(
      context,
      title: 'profile.delete_account.confirm_title'.tr(),
      message: 'profile.delete_account.confirm_message'.tr(),
      confirmLabel: 'profile.delete_account.confirm'.tr(),
      destructive: true,
    );
    if (!ok || !mounted) return;
    context.read<ActionCubit>().run(
      () => UserCaseState().authUseCase.deleteAccount(password),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ActionCubit, ActionState>(
      listener: (context, state) async {
        if (state.status == DataStatus.failure) {
          showMessage(state.message, value: false);
        } else if (state.status == DataStatus.success) {
          showMessage('profile.delete_account.done'.tr(), value: true);
          await endSession(context);
        }
      },
      builder: (context, state) {
        return PageScaffold(
          title: 'profile.delete_account.title'.tr(),
          body: StaggeredColumn(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            offsetY: 16,
            children: [
              const _Warning(),
              SizedBox(height: 16.h),
              AppCard(
                child: AppTextField(
                  label: 'profile.current_password'.tr(),
                  hint: 'profile.delete_account.password_hint'.tr(),
                  controller: _password,
                  obscureText: true,
                  onSubmitted: (_) => _submit(),
                ),
              ),
              SizedBox(height: 20.h),
              _DeleteButton(loading: state.isLoading, onTap: _submit),
            ],
          ),
        );
      },
    );
  }
}

/// The red card listing what the deletion removes.
class _Warning extends StatelessWidget {
  const _Warning();

  @override
  Widget build(BuildContext context) {
    final points = [
      'profile.delete_account.point_profile',
      'profile.delete_account.point_pets',
      'profile.delete_account.point_bookings',
      'profile.delete_account.point_messages',
    ];
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.06),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(14.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.danger.withValues(alpha: 0.12),
                ),
                child: Icon(
                  Icons.warning_amber_rounded,
                  size: 22.w,
                  color: AppColors.danger,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  'profile.delete_account.warning_title'.tr(),
                  style: AppTextStyles.roboto(
                    16,
                    weight: FontWeight.w600,
                    color: AppColors.danger,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.w),
          for (final p in points)
            Padding(
              padding: EdgeInsets.only(bottom: 8.w),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 6.w),
                    child: Container(
                      width: 6.w,
                      height: 6.w,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.danger,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      p.tr(),
                      style: AppTextStyles.roboto(
                        13,
                        color: AppColors.secondary,
                        lineHeight: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(height: 4.w),
          Text(
            'profile.delete_account.irreversible'.tr(),
            style: AppTextStyles.roboto(
              12,
              weight: FontWeight.w500,
              color: AppColors.grey500,
            ),
          ),
        ],
      ),
    );
  }
}

/// The red pill that runs the deletion.
class _DeleteButton extends StatelessWidget {
  final bool loading;
  final VoidCallback onTap;

  const _DeleteButton({required this.loading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: loading ? null : onTap,
      pressedScale: 0.98,
      child: Container(
        height: 52.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.danger,
          borderRadius: BorderRadius.circular(100),
        ),
        child:
            loading
                ? SizedBox(
                  width: 24.w,
                  height: 24.w,
                  child: const CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.white,
                  ),
                )
                : Text(
                  'profile.delete_account.button'.tr(),
                  style: AppTextStyles.roboto(
                    16,
                    weight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
      ),
    );
  }
}
