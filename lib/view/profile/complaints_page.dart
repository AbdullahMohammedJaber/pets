import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/core/user_case_state/user_case_state.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/message_flash.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/app_card.dart';
import 'package:pets/util/widgets/app_icon.dart';
import 'package:pets/util/widgets/app_image.dart';
import 'package:pets/util/widgets/app_text_field.dart';
import 'package:pets/util/widgets/dashed_box.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/util/widgets/primary_button.dart';

class ComplaintsPage extends StatelessWidget {
  const ComplaintsPage({super.key});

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
  final _text = TextEditingController();

  /// An optional photo attached to the complaint.
  String? _image;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1600,
        imageQuality: 85,
      );
      if (file != null) setState(() => _image = file.path);
    } on PlatformException {
      showMessage('pets.form.photo_error'.tr(), value: false);
    }
  }

  void _send() {
    FocusScope.of(context).unfocus();
    final text = _text.text.trim();
    if (text.length < 10) {
      showMessage('complaints.validation'.tr(), value: false);
      return;
    }
    context.read<ActionCubit>().run(
      () =>
          UserCaseState().profileUseCase.sendComplaint(text, imagePath: _image),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ActionCubit, ActionState>(
      listener: (context, state) {
        if (state.status == DataStatus.failure) {
          showMessage(state.message, value: false);
        } else if (state.status == DataStatus.success) {
          showMessage('complaints.sent'.tr(), value: true);
          Navigator.pop(context);
        }
      },
      builder: (context, state) {
        return PageScaffold(
          title: 'complaints.title'.tr(),
          body: StaggeredColumn(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            offsetY: 16,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      label: 'complaints.label'.tr(),
                      hint: 'complaints.hint'.tr(),
                      controller: _text,
                      minLines: 11,
                    ),
                    SizedBox(height: 12.h),
                    _Attachment(
                      image: _image,
                      onPick: _pickImage,
                      onRemove: () => setState(() => _image = null),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.h),
              PrimaryButton(
                label: 'complaints.send'.tr(),
                loading: state.isLoading,
                onTap: _send,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// "Attach an image (optional)" as a dashed row; once picked, a thumbnail
/// with a remove button.
class _Attachment extends StatelessWidget {
  final String? image;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  const _Attachment({
    required this.image,
    required this.onPick,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final picked = image;
    if (picked == null) {
      return Pressable(
        onTap: onPick,
        pressedScale: 0.98,
        child: DashedBox(
          radius: 5.w,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 14.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppIcon(AppAssets.photo, size: 20),
                SizedBox(width: 8.w),
                Text(
                  'complaints.attach'.tr(),
                  style: AppTextStyles.roboto(13, color: AppColors.grey700),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Row(
      children: [
        AppImage(
          picked,
          width: 64.w,
          height: 64.w,
          radius: BorderRadius.circular(8.w),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            'complaints.attached'.tr(),
            style: AppTextStyles.roboto(13, color: AppColors.grey700),
          ),
        ),
        Pressable(
          onTap: onRemove,
          child: Padding(
            padding: EdgeInsets.all(8.w),
            child: Text(
              'complaints.remove'.tr(),
              style: AppTextStyles.roboto(13, color: AppColors.danger),
            ),
          ),
        ),
      ],
    );
  }
}
