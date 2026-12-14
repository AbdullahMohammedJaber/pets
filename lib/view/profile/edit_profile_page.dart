import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pets/core/data/response/profile/profile_model.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/managment/profile/profile_cubits.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/message_flash.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/validators.dart';
import 'package:pets/util/widgets/app_card.dart';
import 'package:pets/util/widgets/app_icon.dart';
import 'package:pets/util/widgets/app_image.dart';
import 'package:pets/util/widgets/app_select_field.dart';
import 'package:pets/util/widgets/app_text_field.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/util/widgets/primary_button.dart';
import 'package:pets/view/profile/change_password_page.dart';

const dialCodes = ['+965', '+966', '+971', '+973', '+974', '+968'];

class EditProfilePage extends StatelessWidget {
  const EditProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => ActionCubit(), child: const _EditView());
  }
}

class _EditView extends StatefulWidget {
  const _EditView();

  @override
  State<_EditView> createState() => _EditViewState();
}

class _EditViewState extends State<_EditView> {
  late final UserProfile? _user = context.read<ProfileCubit>().state.data;
  late String _code = dialCodes.firstWhere(
    (c) => _user?.phone.startsWith(c) ?? false,
    orElse: () => dialCodes.first,
  );
  late final _name = TextEditingController(text: _user?.name);
  late final _phone = TextEditingController(
    text:
        _user?.phone.startsWith(_code) ?? false
            ? _user!.phone.substring(_code.length)
            : _user?.phone,
  );
  late final _email = TextEditingController(text: _user?.email);
  late String? _avatar = _user?.avatar;

  Future<void> _pickAvatar() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        imageQuality: 85,
      );
      if (file != null) setState(() => _avatar = file.path);
    } on PlatformException {
      showMessage('pets.form.photo_error'.tr(), value: false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  void _save() {
    FocusScope.of(context).unfocus();
    String? error;
    if (_name.text.trim().isEmpty) {
      error = 'auth.validation.name';
    } else if (_phone.text.trim().length < 7) {
      error = 'auth.validation.phone';
    } else if (!isValidEmail(_email.text)) {
      error = 'auth.validation.email';
    }
    if (error != null) {
      showMessage(error.tr(), value: false);
      return;
    }
    final profile = UserProfile(
      name: _name.text.trim(),
      phone: '$_code${_phone.text.trim()}',
      email: _email.text.trim(),
      avatar: _avatar,
    );
    final cubit = context.read<ProfileCubit>();
    context.read<ActionCubit>().run(() => cubit.save(profile));
  }

  Future<void> _pickCode() async {
    final code = await showPickerSheet<String>(
      context,
      title: 'auth.fields.phone'.tr(),
      items: dialCodes,
      itemLabel: (c) => c,
      selected: _code,
    );
    if (code != null) setState(() => _code = code);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ActionCubit, ActionState>(
      listener: (context, state) {
        if (state.status == DataStatus.failure) {
          showMessage(state.message, value: false);
        } else if (state.status == DataStatus.success) {
          showMessage('profile.saved'.tr(), value: true);
          Navigator.pop(context);
        }
      },
      builder: (context, state) {
        final codeStyle = AppTextStyles.roboto(14, color: AppColors.grey700);
        return PageScaffold(
          title: 'profile.edit'.tr(),
          body: StaggeredColumn(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            offsetY: 16,
            children: [
              Center(child: _AvatarPicker(avatar: _avatar, onTap: _pickAvatar)),
              SizedBox(height: 16.h),
              AppCard(
                child: Column(
                  children: [
                    AppTextField(
                      label: 'auth.fields.user_name'.tr(),
                      hint: 'auth.fields.user_name_hint'.tr(),
                      controller: _name,
                      textInputAction: TextInputAction.next,
                    ),
                    SizedBox(height: 12.h),
                    AppTextField(
                      label: 'auth.fields.phone'.tr(),
                      hint: '',
                      controller: _phone,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textInputAction: TextInputAction.next,
                      prefix: Pressable(
                        onTap: _pickCode,
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(_code, style: codeStyle),
                              SizedBox(width: 2.w),
                              AppIcon(AppAssets.chevronDown, size: 12),
                              SizedBox(width: 4.w),
                              Text('|', style: codeStyle),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    AppTextField(
                      label: 'auth.fields.email'.tr(),
                      hint: 'auth.fields.email_hint_short'.tr(),
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12.h),
              AppCard(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.w),
                onTap: () => To(context, const ChangePasswordPage()),
                child: Row(
                  children: [
                    AppIcon(AppAssets.lock),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        'profile.change_password'.tr(),
                        style: AppTextStyles.roboto(
                          14,
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                    const AppChevron(),
                  ],
                ),
              ),
              SizedBox(height: 20.h),
              PrimaryButton(
                label: 'profile.save_changes'.tr(),
                loading: state.isLoading,
                onTap: _save,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The user's photo in a circle with an edit badge; tap to pick a new one.
class _AvatarPicker extends StatelessWidget {
  final String? avatar;
  final VoidCallback onTap;

  const _AvatarPicker({required this.avatar, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final size = 88.w;
    return Pressable(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.white, width: 2),
                boxShadow: const [
                  BoxShadow(color: Color(0x14000000), blurRadius: 6),
                ],
              ),
              child: ClipOval(
                child: AppImage(
                  avatar,
                  width: size,
                  height: size,
                  fallback: Container(
                    color: AppColors.iconCircle,
                    alignment: Alignment.center,
                    child: AppIcon(
                      AppAssets.navProfile,
                      size: 32,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              end: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.fieldBorder),
                ),
                child: AppIcon(AppAssets.edit, size: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
