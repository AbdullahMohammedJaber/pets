import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pets/core/data/request/auth/auth_request.dart';
import 'package:pets/managment/auth/auth_cubit.dart';
import 'package:pets/managment/auth/auth_state.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/message_flash.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/validators.dart';
import 'package:pets/util/widgets/app_back_button.dart';
import 'package:pets/util/widgets/app_text_field.dart';
import 'package:pets/util/widgets/primary_button.dart';
import 'package:pets/view/auth/otp_page.dart';
import 'package:pets/view/auth/widgets/auth_scaffold.dart';
import 'package:pets/view/auth/widgets/auth_widgets.dart';

const _minNameLength = 4;

/// Country codes offered next to the phone number, with the number of digits
/// a local number has after the code; Kuwait first, as in the design.
const _dialCodes = {
  '+965': 8, // Kuwait
  '+966': 9, // Saudi Arabia
  '+971': 9, // UAE
  '+973': 8, // Bahrain
  '+974': 8, // Qatar
  '+968': 8, // Oman
};

class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => AuthCubit(), child: const _SignUpView());
  }
}

class _SignUpView extends StatefulWidget {
  const _SignUpView();

  @override
  State<_SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<_SignUpView> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String _dialCode = _dialCodes.keys.first;

  /// Fields the user has typed in; their errors update live from then on.
  final _touched = <TextEditingController>{};

  /// After a submit attempt every field shows its error, typed in or not.
  bool _submitted = false;

  int get _phoneLength => _dialCodes[_dialCode]!;

  String? _nameError() {
    final name = _name.text.trim();
    if (name.isEmpty) return 'auth.validation.name'.tr();
    if (name.length < _minNameLength) {
      return 'auth.validation.name_length'.tr(args: ['$_minNameLength']);
    }
    return null;
  }

  String? _phoneError() =>
      _phone.text.trim().length != _phoneLength
          ? 'auth.validation.phone_length'.tr(args: ['$_phoneLength'])
          : null;

  String? _emailError() =>
      isValidEmail(_email.text) ? null : 'auth.validation.email'.tr();

  String? _passwordError() =>
      _password.text.length < 6 ? 'auth.validation.password_length'.tr() : null;

  String? _confirmError() =>
      _confirm.text != _password.text
          ? 'auth.validation.password_match'.tr()
          : null;

  /// [validate]'s message, once the field is touched or the form submitted.
  String? _shown(TextEditingController field, String? Function() validate) =>
      _submitted || _touched.contains(field) ? validate() : null;

  void _touch(TextEditingController field) =>
      setState(() => _touched.add(field));

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _register() {
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);
    final valid = [
      _nameError,
      _phoneError,
      _emailError,
      _passwordError,
      _confirmError,
    ].every((validate) => validate() == null);
    if (!valid) return;
    context.read<AuthCubit>().register(
      RegisterRequest(
        userName: _name.text.trim(),
        phone: '$_dialCode${_phone.text.trim()}',
        email: _email.text.trim(),
        password: _password.text,
        confirmPassword: _confirm.text,
      ),
    );
  }

  void _onState(BuildContext context, AuthState state) {
    if (state.status == AuthStatus.failure) {
      showMessage(state.message, value: false);
    } else if (state.status == AuthStatus.success &&
        state.action == AuthAction.register) {
      To(
        context,
        OtpPage(
          request: OtpRequest(
            target: _email.text.trim(),
            channel: OtpChannel.email,
            purpose: OtpPurpose.register,
            password: _password.text,
          ),
        ),
      );
    }
  }

  Future<void> _pickDialCode() async {
    final code = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final code in _dialCodes.keys)
                  ListTile(
                    title: Text(
                      code,
                      textDirection: TextDirection.ltr,
                      style: AppTextStyles.roboto(14),
                    ),
                    trailing:
                        code == _dialCode
                            ? const Icon(Icons.check, color: AppColors.primary)
                            : null,
                    onTap: () => Navigator.pop(context, code),
                  ),
              ],
            ),
          ),
    );
    if (code == null) return;
    setState(() {
      _dialCode = code;
      // A shorter country code may leave too many digits behind.
      if (_phone.text.length > _phoneLength) {
        _phone.text = _phone.text.substring(0, _phoneLength);
      }
    });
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
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: AppBackButton(),
              ),
              SizedBox(height: 24.h),
              AuthTitle(
                title: 'auth.sign_up.title'.tr(),
                subtitle: 'auth.sign_up.subtitle'.tr(),
              ),
              SizedBox(height: 24.h),
              AppTextField(
                label: 'auth.fields.user_name'.tr(),
                hint: 'auth.fields.user_name_hint'.tr(),
                controller: _name,
                keyboardType: TextInputType.name,
                textInputAction: TextInputAction.next,
                onChanged: (_) => _touch(_name),
                errorText: _shown(_name, _nameError),
              ),
              SizedBox(height: 12.h),
              AppTextField(
                label: 'auth.fields.phone'.tr(),
                hint: '',
                controller: _phone,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(_phoneLength),
                ],
                prefix: _DialCodeButton(code: _dialCode, onTap: _pickDialCode),
                onChanged: (_) => _touch(_phone),
                errorText: _shown(_phone, _phoneError),
              ),
              SizedBox(height: 12.h),
              AppTextField(
                label: 'auth.fields.email'.tr(),
                hint: 'auth.fields.email_hint_short'.tr(),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                onChanged: (_) => _touch(_email),
                errorText: _shown(_email, _emailError),
              ),
              SizedBox(height: 12.h),
              AppTextField(
                label: 'auth.fields.password'.tr(),
                hint: 'auth.fields.password_hint'.tr(),
                controller: _password,
                obscureText: true,
                textInputAction: TextInputAction.next,
                onChanged: (_) => _touch(_password),
                errorText: _shown(_password, _passwordError),
              ),
              SizedBox(height: 12.h),
              AppTextField(
                label: 'auth.fields.confirm_password'.tr(),
                hint: 'auth.fields.confirm_password_hint'.tr(),
                controller: _confirm,
                obscureText: true,
                onChanged: (_) => _touch(_confirm),
                errorText: _shown(_confirm, _confirmError),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _register(),
              ),
              SizedBox(height: 24.h),
              PrimaryButton(
                label: 'auth.sign_up.submit'.tr(),
                loading: state.isLoading(AuthAction.register),
                onTap: _register,
              ),
              SizedBox(height: 16.73.h),
              OrDivider(label: 'auth.or'.tr()),
              SizedBox(height: 24.h),
              AuthPromptLink(
                text: 'auth.sign_up.have_account'.tr(),
                action: 'auth.sign_up.login'.tr(),
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// "+965 ⌄ |" in front of the phone number.
class _DialCodeButton extends StatelessWidget {
  final String code;
  final VoidCallback onTap;

  const _DialCodeButton({required this.code, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.roboto(14, color: AppColors.grey700);
    return Pressable(
      onTap: onTap,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(code, style: style),
            SizedBox(width: 2.w),
            SvgPicture.asset(AppAssets.chevronDown, width: 12.w, height: 12.w),
            SizedBox(width: 4.w),
            Text('|', style: style),
          ],
        ),
      ),
    );
  }
}
