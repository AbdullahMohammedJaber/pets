import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/request/auth/auth_request.dart';
import 'package:pets/managment/auth/auth_cubit.dart';
import 'package:pets/managment/auth/auth_state.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/message_flash.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/app_back_button.dart';
import 'package:pets/util/widgets/app_text_field.dart';
import 'package:pets/util/widgets/primary_button.dart';
import 'package:pets/view/auth/password_updated_page.dart';
import 'package:pets/view/auth/widgets/auth_scaffold.dart';
import 'package:pets/view/auth/widgets/auth_widgets.dart';

/// Sets a new password for [email] with the verified reset [code].
class ResetPasswordPage extends StatelessWidget {
  final String email;
  final String code;

  const ResetPasswordPage({super.key, required this.email, required this.code});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(),
      child: _ResetPasswordView(email: email, code: code),
    );
  }
}

class _ResetPasswordView extends StatefulWidget {
  final String email;
  final String code;

  const _ResetPasswordView({required this.email, required this.code});

  @override
  State<_ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<_ResetPasswordView> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    String? error;
    if (_password.text.length < 6) {
      error = 'auth.validation.password_length';
    } else if (_confirm.text != _password.text) {
      error = 'auth.validation.password_match';
    }
    if (error != null) {
      showMessage(error.tr(), value: false);
      return;
    }
    context.read<AuthCubit>().resetPassword(
      ResetPasswordRequest(
        email: widget.email,
        code: widget.code,
        password: _password.text,
        confirmPassword: _confirm.text,
      ),
    );
  }

  void _onState(BuildContext context, AuthState state) {
    if (state.status == AuthStatus.failure) {
      showMessage(state.message, value: false);
    } else if (state.status == AuthStatus.success &&
        state.action == AuthAction.resetPassword) {
      ToRemove(context, const PasswordUpdatedPage());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: _onState,
      builder: (context, state) {
        return AuthScaffold(
          child: StaggeredColumn(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            offsetY: 16,
            children: [
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppBackButton(),
              ),
              SizedBox(height: 24.h),
              AuthTitle(
                title: 'auth.reset.title'.tr(),
                subtitle: 'auth.reset.subtitle'.tr(),
              ),
              SizedBox(height: 35.h),
              AppTextField(
                label: 'auth.fields.new_password'.tr(),
                hint: 'auth.fields.password_hint'.tr(),
                controller: _password,
                obscureText: true,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: 12.h),
              AppTextField(
                label: 'auth.fields.confirm_password'.tr(),
                hint: 'auth.fields.confirm_password_hint'.tr(),
                controller: _confirm,
                obscureText: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
              ),
              SizedBox(height: 24.h),
              PrimaryButton(
                label: 'auth.reset.submit'.tr(),
                loading: state.isLoading(AuthAction.resetPassword),
                onTap: _submit,
              ),
            ],
          ),
        );
      },
    );
  }
}
