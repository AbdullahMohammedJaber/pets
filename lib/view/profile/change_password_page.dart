import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/request/auth/auth_request.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/core/user_case_state/user_case_state.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/message_flash.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/app_card.dart';
import 'package:pets/util/widgets/app_text_field.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/util/widgets/primary_button.dart';

class ChangePasswordPage extends StatelessWidget {
  const ChangePasswordPage({super.key});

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
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    String? error;
    if (_current.text.isEmpty) {
      error = 'auth.validation.password';
    } else if (_new.text.length < 6) {
      error = 'auth.validation.password_length';
    } else if (_confirm.text != _new.text) {
      error = 'auth.validation.password_match';
    }
    if (error != null) {
      showMessage(error.tr(), value: false);
      return;
    }
    final request = ChangePasswordRequest(
      currentPassword: _current.text,
      newPassword: _new.text,
      confirmPassword: _confirm.text,
    );
    context.read<ActionCubit>().run(
      () => UserCaseState().authUseCase.changePassword(request),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ActionCubit, ActionState>(
      listener: (context, state) {
        if (state.status == DataStatus.failure) {
          showMessage(state.message, value: false);
        } else if (state.status == DataStatus.success) {
          showMessage('profile.password_changed'.tr(), value: true);
          Navigator.pop(context);
        }
      },
      builder: (context, state) {
        return PageScaffold(
          title: 'profile.change_password'.tr(),
          body: StaggeredColumn(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            offsetY: 16,
            children: [
              AppCard(
                child: Column(
                  children: [
                    AppTextField(
                      label: 'profile.current_password'.tr(),
                      hint: 'profile.current_password_hint'.tr(),
                      controller: _current,
                      obscureText: true,
                      textInputAction: TextInputAction.next,
                    ),
                    SizedBox(height: 12.h),
                    AppTextField(
                      label: 'auth.fields.new_password'.tr(),
                      hint: 'profile.new_password_hint'.tr(),
                      controller: _new,
                      obscureText: true,
                      textInputAction: TextInputAction.next,
                    ),
                    SizedBox(height: 12.h),
                    AppTextField(
                      label: 'auth.fields.confirm_password'.tr(),
                      hint: 'profile.confirm_password_hint'.tr(),
                      controller: _confirm,
                      obscureText: true,
                      onSubmitted: (_) => _submit(),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.h),
              PrimaryButton(
                label: 'profile.change_password'.tr(),
                loading: state.isLoading,
                onTap: _submit,
              ),
            ],
          ),
        );
      },
    );
  }
}
