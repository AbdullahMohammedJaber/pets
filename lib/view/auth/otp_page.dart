import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/request/auth/auth_request.dart';
import 'package:pets/managment/auth/auth_cubit.dart';
import 'package:pets/managment/auth/auth_state.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/message_flash.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/validators.dart';
import 'package:pets/util/widgets/app_back_button.dart';
import 'package:pets/util/widgets/primary_button.dart';
import 'package:pets/view/auth/reset_password_page.dart';
import 'package:pets/view/auth/widgets/auth_scaffold.dart';
import 'package:pets/view/auth/widgets/auth_widgets.dart';
import 'package:pets/view/auth/widgets/otp_input.dart';
import 'package:pets/view/pets/lets_meet_pet_page.dart';

const _otpLength = 6;

/// How long a sent code stays valid; after that only "Resend" helps.
const _otpValidity = 60;

/// Verifies the code sent for [request]: after sign up it signs the user in,
/// for a password reset it opens [ResetPasswordPage].
class OtpPage extends StatelessWidget {
  final OtpRequest request;

  const OtpPage({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(),
      child: _OtpView(request: request),
    );
  }
}

class _OtpView extends StatefulWidget {
  final OtpRequest request;

  const _OtpView({required this.request});

  @override
  State<_OtpView> createState() => _OtpViewState();
}

class _OtpViewState extends State<_OtpView> {
  final _code = TextEditingController();
  Timer? _timer;
  int _secondsLeft = _otpValidity;

  bool get _expired => _secondsLeft == 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  // Called from initState too, so it sets the fields directly and leaves the
  // rebuild to the caller.

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = _otpValidity;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_expired) timer.cancel();
    });
  }

  void _verify() {
    FocusScope.of(context).unfocus();
    if (_expired) {
      showMessage('auth.otp.expired'.tr(), value: false);
      return;
    }
    if (_code.text.length != _otpLength) {
      showMessage('auth.validation.otp'.tr(), value: false);
      return;
    }
    context.read<AuthCubit>().verifyOtp(
      VerifyOtpRequest(otp: widget.request, code: _code.text),
    );
  }

  void _onState(BuildContext context, AuthState state) {
    if (state.status == AuthStatus.failure) {
      showMessage(state.message, value: false);
    } else if (state.status == AuthStatus.success) {
      if (state.action == AuthAction.sendOtp) {
        _code.clear();
        setState(_startTimer);
        showMessage('auth.otp.resent'.tr(), value: true);
      } else if (state.action == AuthAction.verifyOtp) {
        if (widget.request.purpose == OtpPurpose.resetPassword) {
          ToRemove(
            context,
            ResetPasswordPage(email: widget.request.target, code: _code.text),
          );
        } else {
          // A new account starts by adding its first pet.
          toRemoveAll(const LetsMeetPetPage());
        }
      }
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
              AuthTitle.rich(
                title: 'auth.otp.title'.tr(),
                subtitle: Text.rich(
                  TextSpan(
                    text: 'auth.otp.sent_to'.tr(),
                    children: [
                      TextSpan(
                        text: maskEmail(widget.request.target),
                        style: AppTextStyles.roboto(
                          14,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  style: AuthTitle.subtitleStyle,
                ),
              ),
              SizedBox(height: 36.h),
              OtpInput(controller: _code, length: _otpLength),
              SizedBox(height: 16.h),
              _OtpCountdown(secondsLeft: _secondsLeft),
              SizedBox(height: 20.h),
              AuthPromptLink(
                text: 'auth.otp.not_received'.tr(),
                action: 'auth.otp.resend'.tr(),
                onTap:
                    state.isLoading(AuthAction.sendOtp)
                        ? null
                        : () =>
                            context.read<AuthCubit>().sendOtp(widget.request),
              ),
              SizedBox(height: 36.h),
              PrimaryButton(
                label: 'auth.otp.submit'.tr(),
                loading: state.isLoading(AuthAction.verifyOtp),
                enabled: !_expired,
                onTap: _verify,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// "The code expires in 00:42", or "The code has expired" once time is up.
class _OtpCountdown extends StatelessWidget {
  final int secondsLeft;

  const _OtpCountdown({required this.secondsLeft});

  @override
  Widget build(BuildContext context) {
    if (secondsLeft == 0) {
      return Text(
        'auth.otp.expired'.tr(),
        textAlign: TextAlign.center,
        style: AppTextStyles.roboto(14, color: AppColors.error),
      );
    }
    final minutes = (secondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (secondsLeft % 60).toString().padLeft(2, '0');
    return Text.rich(
      TextSpan(
        text: 'auth.otp.expires_in'.tr(),
        children: [
          TextSpan(
            text: '$minutes:$seconds',
            style: AppTextStyles.roboto(
              14,
              weight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
      style: AppTextStyles.roboto(14, color: AppColors.grey700),
    );
  }
}
