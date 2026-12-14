import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pets/core/data/request/auth/auth_request.dart';
import 'package:pets/managment/auth/auth_cubit.dart';
import 'package:pets/managment/auth/auth_state.dart';
import 'package:pets/managment/auth/helper_auth.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/message_flash.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/validators.dart';
import 'package:pets/util/widgets/app_text_field.dart';
import 'package:pets/util/widgets/primary_button.dart';
import 'package:pets/view/auth/otp_page.dart';
import 'package:pets/view/auth/sign_up_page.dart';
import 'package:pets/view/auth/widgets/auth_scaffold.dart';
import 'package:pets/view/auth/widgets/auth_widgets.dart';
import 'package:pets/view/main/main_shell.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => AuthCubit(), child: const _LoginView());
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _remember = HelperAuth.rememberMe;
  OtpRequest? _pendingOtp;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _login() {
    FocusScope.of(context).unfocus();
    String? error;
    if (!isValidEmail(_email.text)) {
      error = 'auth.validation.email';
    } else if (_password.text.isEmpty) {
      error = 'auth.validation.password';
    }
    if (error != null) {
      showMessage(error.tr(), value: false);
      return;
    }
    context.read<AuthCubit>().login(
      LoginRequest(email: _email.text.trim(), password: _password.text),
    );
  }

  /// There is no separate "forgot password" screen in the design: the code
  /// is sent to the email typed in the login form.
  void _forgotPassword() {
    FocusScope.of(context).unfocus();
    if (!isValidEmail(_email.text)) {
      showMessage('auth.validation.email_for_reset'.tr(), value: false);
      return;
    }
    _pendingOtp = OtpRequest(
      target: _email.text.trim(),
      channel: OtpChannel.email,
      purpose: OtpPurpose.resetPassword,
    );
    context.read<AuthCubit>().sendOtp(_pendingOtp!);
  }

  Future<void> _onState(BuildContext context, AuthState state) async {
    if (state.isEmailNotVerified) {
      // Send a fresh code and finish the sign up from the OTP page.
      showMessage(state.message, value: false);
      _pendingOtp = OtpRequest(
        target: _email.text.trim(),
        channel: OtpChannel.email,
        purpose: OtpPurpose.register,
        password: _password.text,
      );
      context.read<AuthCubit>().sendOtp(_pendingOtp!);
    } else if (state.status == AuthStatus.failure) {
      showMessage(state.message, value: false);
    } else if (state.status == AuthStatus.success) {
      if (state.action == AuthAction.login) {
        await HelperAuth.setRememberMe(_remember);
        toRemoveAll(const MainShell());
      } else if (state.action == AuthAction.sendOtp && _pendingOtp != null) {
        if (context.mounted) To(context, OtpPage(request: _pendingOtp!));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: _onState,
      builder: (context, state) {
        return AuthScaffold(
          centered: true,
          child: StaggeredColumn(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            offsetY: 16,
            children: [
              Center(
                child: SvgPicture.asset(
                  AppAssets.logo,
                  width: 175.w,
                  height: 78.w,
                ),
              ),
              SizedBox(height: 36.h),
              AuthTitle(
                title: 'auth.login.title'.tr(),
                subtitle: 'auth.login.subtitle'.tr(),
              ),
              SizedBox(height: 24.h),
              AppTextField(
                label: 'auth.fields.email'.tr(),
                hint: 'auth.fields.email_hint'.tr(),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: 8.37.h),
              AppTextField(
                label: 'auth.fields.password'.tr(),
                hint: 'auth.fields.password_hint'.tr(),
                controller: _password,
                obscureText: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _login(),
              ),
              SizedBox(height: 16.73.h),
              Row(
                children: [
                  _RememberMe(
                    value: _remember,
                    onChanged: (v) => setState(() => _remember = v),
                  ),
                  const Spacer(),
                  Pressable(
                    onTap:
                        state.isLoading(AuthAction.sendOtp)
                            ? null
                            : _forgotPassword,
                    child: Text(
                      'auth.login.forgot_password'.tr(),
                      style: AppTextStyles.roboto(
                        12,
                        weight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 25.09.h),
              PrimaryButton(
                label: 'auth.login.submit'.tr(),
                loading: state.isLoading(AuthAction.login),
                onTap: _login,
              ),
              SizedBox(height: 16.73.h),
              OrDivider(label: 'auth.or'.tr()),
              SizedBox(height: 24.h),
              AuthPromptLink(
                text: 'auth.login.no_account'.tr(),
                action: 'auth.login.sign_up'.tr(),
                onTap: () => To(context, const SignUpPage()),
              ),
              SizedBox(height: 16.h),
              Center(
                child: Pressable(
                  onTap: () => toRemoveAll(const MainShell()),
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 4.h),
                    child: Text(
                      'guest.continue'.tr(),
                      style: AppTextStyles.roboto(
                        14,
                        weight: FontWeight.w600,
                        color: AppColors.primary,
                      ).copyWith(decoration: TextDecoration.underline),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RememberMe extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const _RememberMe({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => onChanged(!value),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 19.86.w,
            height: 19.86.w,
            child: AnimatedToggleIcon(
              value: value,
              on: Center(
                child: Container(
                  width: 11.59.w,
                  height: 11.59.w,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(1.66.w),
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 10.w,
                    color: AppColors.white,
                  ),
                ),
              ),
              off: SvgPicture.asset(
                AppAssets.checkbox,
                width: 19.86.w,
                height: 19.86.w,
              ),
            ),
          ),
          SizedBox(width: 5.23.w),
          Text(
            'auth.login.remember_me'.tr(),
            style: AppTextStyles.roboto(12, color: AppColors.grey500),
          ),
        ],
      ),
    );
  }
}
