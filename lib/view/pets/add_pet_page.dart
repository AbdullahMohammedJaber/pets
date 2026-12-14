import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pets/core/data/response/pet/pet_model.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/managment/pets/pets_cubit.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/message_flash.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/widgets/app_icon.dart';
import 'package:pets/util/widgets/app_image.dart';
import 'package:pets/util/widgets/app_select_field.dart';
import 'package:pets/util/widgets/app_text_field.dart';
import 'package:pets/util/widgets/dashed_box.dart';
import 'package:pets/util/widgets/load_on_open.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/util/widgets/primary_button.dart';
import 'package:pets/util/widgets/state_views.dart';
import 'package:pets/view/common/result_page.dart';
import 'package:pets/view/main/main_shell.dart';
import 'package:pets/view/pets/widgets/pet_type_picker.dart';

/// "Meet your pet" (add) or "Edit Pet" when [pet] is given.
class AddPetPage extends StatelessWidget {
  final PetModel? pet;

  /// Opened from "Let's meet your pet" after sign up: "Continue" then
  /// enters the app instead of going back.
  final bool fromOnboarding;

  const AddPetPage({super.key, this.pet, this.fromOnboarding = false});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ActionCubit()),
        BlocProvider(
          create: (_) {
            final breeds = PetBreedsCubit();
            if (pet case final pet?) breeds.loadFor(pet.type.id);
            return breeds;
          },
        ),
      ],
      child: LoadOnOpen(
        // The app-wide pet types: fetched once, shared with Filters.
        onOpen: (context) => context.read<PetTypesCubit>().ensureLoaded(),
        child: _AddPetView(pet: pet, fromOnboarding: fromOnboarding),
      ),
    );
  }
}

class _AddPetView extends StatefulWidget {
  final PetModel? pet;
  final bool fromOnboarding;

  const _AddPetView({required this.pet, required this.fromOnboarding});

  @override
  State<_AddPetView> createState() => _AddPetViewState();
}

class _AddPetViewState extends State<_AddPetView> {
  late final PetModel? _initial = widget.pet;
  late final _name = TextEditingController(text: _initial?.name);
  late final _age = TextEditingController(text: _initial?.age);
  late final _weight = TextEditingController(
    text: _initial?.weightKg == null ? '' : _format(_initial!.weightKg!),
  );
  late final _notes = TextEditingController(text: _initial?.notes);
  late String? _photo = _initial?.image;
  late PetTypeModel? _type = _initial?.type;
  late PetBreedModel? _breed = _initial?.breed;
  late PetGender? _gender = _initial?.gender;

  /// The pet being saved, kept for the success page.
  PetModel? _saved;

  bool get _isEdit => _initial != null;

  static String _format(double v) => v % 1 == 0 ? '${v.toInt()}' : '$v';

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _weight.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (file != null) setState(() => _photo = file.path);
    } on PlatformException {
      showMessage('pets.form.photo_error'.tr(), value: false);
    }
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    String? error;
    if (_name.text.trim().isEmpty) {
      error = 'pets.form.validation.name';
    } else if (_type == null) {
      error = 'pets.form.validation.type';
    }
    if (error != null) {
      showMessage(error.tr(), value: false);
      return;
    }
    final pet = PetModel(
      id: _initial?.id ?? '',
      name: _name.text.trim(),
      type: _type!,
      breed: _breed,
      gender: _gender,
      age: _age.text.trim(),
      weightKg: double.tryParse(_weight.text.trim().replaceAll(',', '.')),
      heightCm: _initial?.heightCm,
      nutrition: _initial?.nutrition ?? '',
      notes: _notes.text.trim(),
      image: _photo,
    );
    _saved = pet;
    final pets = context.read<PetsCubit>();
    context.read<ActionCubit>().run(() => pets.save(pet));
  }

  void _onState(BuildContext context, ActionState state) {
    if (state.status == DataStatus.failure) {
      // The backend's reason (e.g. a field error) on top of the error page.
      showMessage(state.message, value: false);
      To(context, ResultPage.error(onRetry: () => Navigator.pop(context)));
    } else if (state.status == DataStatus.success) {
      if (_isEdit) {
        showMessage('pets.form.saved'.tr(), value: true);
        Navigator.pop(context, _saved);
        return;
      }
      ToRemove(
        context,
        ResultPage(
          image: AppAssets.successEmblem,
          title: 'pets.added.title'.tr(),
          actionLabel: 'pets.added.continue'.tr(),
          onAction:
              widget.fromOnboarding
                  ? () => toRemoveAll(const MainShell())
                  : popToRoot,
          secondaryLabel: 'pets.added.another'.tr(),
          onSecondary:
              () => toReplaceTop(
                AddPetPage(fromOnboarding: widget.fromOnboarding),
              ),
        ),
      );
    }
  }

  void _selectType(PetTypeModel type) {
    if (type.id == _type?.id) return;
    setState(() {
      _type = type;
      _breed = null;
    });
    context.read<PetBreedsCubit>().loadFor(type.id);
  }

  /// The selected type's breeds, fetched fresh; null after reporting why
  /// they can't be shown.
  Future<List<PetBreedModel>?> _refreshBreeds() async {
    if (_type == null) {
      showMessage('pets.form.validation.type'.tr(), value: false);
      return null;
    }
    final cubit = context.read<PetBreedsCubit>();
    await cubit.load();
    final state = cubit.state;
    if (state.isFailure) {
      showMessage('general.error'.tr(), value: false);
      return null;
    }
    return state.data ?? const [];
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ActionCubit, ActionState>(
      listener: _onState,
      builder: (context, state) {
        return PageScaffold(
          title: (_isEdit ? 'pets.form.edit_title' : 'pets.form.title').tr(),
          largeTitle: true,
          body: StaggeredColumn(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            offsetY: 16,
            children: [
              FieldLabel('pets.form.photo'.tr()),
              SizedBox(height: 5.h),
              _PhotoPicker(photo: _photo, onTap: _pickPhoto),
              SizedBox(height: 12.h),
              AppTextField(
                label: 'pets.form.name'.tr(),
                hint: 'pets.form.name_hint'.tr(),
                controller: _name,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: 12.h),
              FieldLabel('pets.form.type'.tr()),
              SizedBox(height: 8.h),
              _TypesField(selected: _type, onTap: _selectType),
              SizedBox(height: 12.h),
              BlocBuilder<PetBreedsCubit, DataState<List<PetBreedModel>>>(
                builder: (context, breeds) {
                  final items = breeds.data ?? const <PetBreedModel>[];
                  return AppSelectField<PetBreedModel>(
                    label: 'pets.form.lineage'.tr(),
                    hint: 'pets.form.lineage_hint'.tr(),
                    // The list's own item, so the sheet can tick it.
                    value:
                        items.where((b) => b.id == _breed?.id).firstOrNull ??
                        _breed,
                    items: items,
                    itemLabel: (b) => b.name,
                    onChanged: (b) => setState(() => _breed = b),
                    // Breeds can change on the backend while the form is
                    // open, so every tap fetches them again.
                    refresh: _refreshBreeds,
                    onEmpty:
                        () => showMessage(
                          'pets.form.no_breeds'.tr(),
                          value: false,
                        ),
                  );
                },
              ),
              SizedBox(height: 12.h),
              AppSelectField<PetGender>(
                label: 'pets.form.gender'.tr(),
                hint: 'pets.form.gender_hint'.tr(),
                value: _gender,
                items: PetGender.values,
                itemLabel: (g) => g.labelKey.tr(),
                onChanged: (g) => setState(() => _gender = g),
              ),
              SizedBox(height: 12.h),
              AppTextField(
                label: 'pets.form.age'.tr(),
                hint: 'pets.form.age_hint'.tr(),
                controller: _age,
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: 12.h),
              AppTextField(
                label: 'pets.form.weight'.tr(),
                hint: 'pets.form.weight_hint'.tr(),
                controller: _weight,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                ],
                textInputAction: TextInputAction.next,
              ),
              SizedBox(height: 12.h),
              AppTextField(
                label: 'pets.form.notes'.tr(),
                hint: 'pets.form.notes_hint'.tr(),
                controller: _notes,
                minLines: 3,
              ),
              SizedBox(height: 24.h),
              PrimaryButton(
                label: (_isEdit ? 'pets.form.save' : 'pets.form.add').tr(),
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

/// The backend's pet types as tiles, with loading and retry states.
class _TypesField extends StatelessWidget {
  final PetTypeModel? selected;
  final ValueChanged<PetTypeModel> onTap;

  const _TypesField({required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PetTypesCubit, DataState<List<PetTypeModel>>>(
      builder: (context, state) {
        final types = state.data;
        if (types == null) {
          return SizedBox(
            height: 78.w,
            child:
                state.isFailure
                    ? Pressable(
                      onTap: context.read<PetTypesCubit>().load,
                      child: Center(
                        child: Text(
                          'pets.form.types_error'.tr(),
                          textAlign: TextAlign.center,
                          style: AppTextStyles.roboto(
                            12,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    )
                    : const LoadingView(),
          );
        }
        return PetTypePicker<PetTypeModel>(
          types: types,
          // Matched by id: an edited pet's type comes from another response.
          selected: {
            for (final t in types)
              if (t.id == selected?.id) t,
          },
          imageOf: (type) => type.icon,
          labelOf: (type) => type.name,
          onTap: onTap,
        );
      },
    );
  }
}

/// The dashed "Choose a Photo" box; shows the picked photo once chosen.
class _PhotoPicker extends StatelessWidget {
  final String? photo;
  final VoidCallback onTap;

  const _PhotoPicker({required this.photo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: DashedBox(
        radius: 5.w,
        child: SizedBox(
          height: 141.w,
          width: double.infinity,
          child:
              photo != null
                  ? Stack(
                    fit: StackFit.expand,
                    children: [
                      AppImage(photo),
                      PositionedDirectional(
                        end: 8.w,
                        bottom: 8.w,
                        child: Container(
                          padding: EdgeInsets.all(6.w),
                          decoration: const BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                          ),
                          child: AppIcon(AppAssets.edit, size: 18),
                        ),
                      ),
                    ],
                  )
                  : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppIcon(AppAssets.photo, size: 30),
                      SizedBox(height: 16.w),
                      Text(
                        'pets.form.choose_photo'.tr(),
                        style: AppTextStyles.roboto(
                          14,
                          weight: FontWeight.w600,
                          color: AppColors.grey900,
                        ),
                      ),
                      SizedBox(height: 9.w),
                      Text(
                        'pets.form.photo_formats'.tr(),
                        style: AppTextStyles.roboto(
                          12,
                          color: AppColors.grey500,
                        ),
                      ),
                    ],
                  ),
        ),
      ),
    );
  }
}
