import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:pets/core/data/response/profile/profile_model.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/managment/profile/profile_cubits.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/location/current_location.dart';
import 'package:pets/util/message_flash.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/app_card.dart';
import 'package:pets/util/widgets/app_icon.dart';
import 'package:pets/util/widgets/app_select_field.dart';
import 'package:pets/util/widgets/app_text_field.dart';
import 'package:pets/util/widgets/confirm_dialog.dart';
import 'package:pets/util/widgets/guest_views.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/util/widgets/primary_button.dart';
import 'package:pets/util/widgets/state_views.dart';

/// Names offered for a new location.
const _locationNames = ['home', 'work', 'other'];

class AddressesPage extends StatelessWidget {
  const AddressesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AddressesCubit()..load()),
        BlocProvider(create: (_) => ActionCubit()),
      ],
      child: const _AddressesView(),
    );
  }
}

class _AddressesView extends StatefulWidget {
  const _AddressesView();

  @override
  State<_AddressesView> createState() => _AddressesViewState();
}

class _AddressesViewState extends State<_AddressesView> {
  String? _name;

  /// The name typed in when "Other" is picked.
  final _customName = TextEditingController();

  /// The marked location, filled with the address of the current position.
  final _details = TextEditingController();

  /// Free text sent as `addressDetails` (building, floor, landmark…).
  final _description = TextEditingController();

  bool _isDefault = false;

  /// The coordinates the backend requires, from the device's location.
  Position? _position;
  bool _locating = false;

  bool get _isOther => _name == 'other';

  @override
  void dispose() {
    _customName.dispose();
    _details.dispose();
    _description.dispose();
    super.dispose();
  }

  /// Reads the current location; [quiet] skips the success toast (when it
  /// runs as part of saving).
  Future<bool> _locate({bool quiet = false}) async {
    if (_locating) return false;
    setState(() => _locating = true);
    final (position, error) = await currentPosition();
    // Turn the fix into a readable address and put it in the field.
    final address =
        position == null
            ? null
            : await addressOf(
              position,
              languageCode: mounted ? context.locale.languageCode : null,
            );
    if (!mounted) return false;
    setState(() {
      _locating = false;
      if (position != null) _position = position;
    });
    if (address != null) {
      _details.value = TextEditingValue(
        text: address,
        selection: TextSelection.collapsed(offset: address.length),
      );
    }
    if (error != null) {
      showMessage('location.errors.${error.name}'.tr(), value: false);
      if (error == LocationError.deniedForever) {
        await Geolocator.openAppSettings();
      }
      return false;
    }
    if (!quiet) showMessage('addresses.located'.tr(), value: true);
    return true;
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (_name == null) {
      showMessage('addresses.validation.name'.tr(), value: false);
      return;
    }
    final name =
        _isOther ? _customName.text.trim() : 'addresses.names.$_name'.tr();
    if (name.isEmpty) {
      showMessage('addresses.validation.custom_name'.tr(), value: false);
      return;
    }
    // Locating also fills the field, so do it before checking the text.
    if (_position == null && !await _locate(quiet: true)) return;
    if (!mounted) return;
    if (_details.text.trim().isEmpty) {
      showMessage('addresses.validation.location'.tr(), value: false);
      return;
    }
    final cubit = context.read<AddressesCubit>();
    final description = _description.text.trim();
    final address = AddressModel(
      id: '',
      name: name,
      // Without a description, the marked address is sent instead.
      details: description.isEmpty ? _details.text.trim() : description,
      latitude: _position!.latitude,
      longitude: _position!.longitude,
      // The first saved location is always the default one.
      isDefault: _isDefault || (cubit.state.data?.isEmpty ?? true),
    );
    context.read<ActionCubit>().run(() => cubit.add(address));
  }

  Future<void> _manage(AddressModel address) async {
    final cubit = context.read<AddressesCubit>();
    final actions = [if (!address.isDefault) 'make_default', 'delete'];
    final action = await showPickerSheet<String>(
      context,
      title: address.name,
      items: actions,
      itemLabel: (a) => 'addresses.$a'.tr(),
    );
    if (action == null || !mounted) return;
    if (action == 'delete') {
      final ok = await showConfirmDialog(
        context,
        title: 'addresses.delete_title'.tr(),
        message: 'addresses.delete_message'.tr(args: [address.name]),
        confirmLabel: 'addresses.delete'.tr(),
        destructive: true,
      );
      if (!ok) return;
    }
    showBoatToast();
    final result =
        action == 'delete'
            ? await cubit.delete(address)
            : await cubit.setDefault(address);
    closeAllLoading();
    if (result.isSuccess) {
      if (action == 'delete') {
        showMessage('addresses.deleted'.tr(), value: true);
      }
    } else {
      showMessage(failureMessage(result), value: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ActionCubit, ActionState>(
      listener: (context, state) {
        if (state.status == DataStatus.failure) {
          showMessage(state.message, value: false);
        } else if (state.status == DataStatus.success) {
          showMessage('addresses.saved'.tr(), value: true);
          setState(() {
            _name = null;
            _position = null;
            _isDefault = false;
          });
          _customName.clear();
          _details.clear();
          _description.clear();
        }
      },
      child: PageScaffold(
        title: 'addresses.title'.tr(),
        horizontalPadding: 0,
        body: BlocBuilder<AddressesCubit, DataState<List<AddressModel>>>(
          buildWhen: (a, b) => a.isUnauthorized != b.isUnauthorized,
          builder: (context, state) {
            // 401: no account (or the session is gone), nothing to manage.
            if (state.isUnauthorized) {
              return LoginRequiredView(
                message: 'addresses.login_required'.tr(),
              );
            }
            return _content();
          },
        ),
      ),
    );
  }

  Widget _content() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 25.w),
          child: SectionTitle('addresses.saved_title'.tr()),
        ),
        SizedBox(height: 12.h),
        BlocBuilder<AddressesCubit, DataState<List<AddressModel>>>(
          builder: (context, state) {
            final list = state.data;
            if (list == null) {
              return state.isFailure
                  ? ErrorView(
                    message: state.message,
                    onRetry: context.read<AddressesCubit>().load,
                  )
                  : const LoadingView();
            }
            if (list.isEmpty) {
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 25.w),
                child: Text(
                  'addresses.empty'.tr(),
                  style: AppTextStyles.roboto(14, color: AppColors.grey500),
                ),
              );
            }
            return SizedBox(
              height: 85.w,
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: 25.w),
                scrollDirection: Axis.horizontal,
                itemCount: list.length,
                separatorBuilder: (_, __) => SizedBox(width: 12.w),
                itemBuilder:
                    (_, i) => FadeSlideIn.staggered(
                      index: i,
                      offsetX: 16,
                      offsetY: 0,
                      child: _AddressCard(
                        address: list[i],
                        onTap: () => _manage(list[i]),
                      ),
                    ),
              ),
            );
          },
        ),
        SizedBox(height: 32.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 25.w),
          child: SectionTitle('addresses.add_title'.tr()),
        ),
        SizedBox(height: 12.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 25.w),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSelectField<String>(
                  label: 'addresses.name'.tr(),
                  hint: 'addresses.name_hint'.tr(),
                  value: _name,
                  items: _locationNames,
                  itemLabel: (n) => 'addresses.names.$n'.tr(),
                  onChanged: (n) => setState(() => _name = n),
                ),
                // "Other" asks for the name itself.
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  alignment: Alignment.topCenter,
                  child:
                      _isOther
                          ? Padding(
                            padding: EdgeInsets.only(top: 12.h),
                            child: AppTextField(
                              label: 'addresses.custom_name'.tr(),
                              hint: 'addresses.custom_name_hint'.tr(),
                              controller: _customName,
                              textInputAction: TextInputAction.next,
                            ),
                          )
                          : const SizedBox(width: double.infinity),
                ),
                SizedBox(height: 12.h),
                AppTextField(
                  label: 'addresses.mark'.tr(),
                  hint: 'addresses.mark_hint'.tr(),
                  controller: _details,
                  // Tinted once the coordinates are set.
                  suffix: Pressable(
                    onTap: _locating ? null : _locate,
                    child:
                        _locating
                            ? SizedBox(
                              width: 20.w,
                              height: 20.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary,
                              ),
                            )
                            : AppIcon(
                              AppAssets.currentLocation,
                              color:
                                  _position == null ? null : AppColors.primary,
                            ),
                  ),
                ),
                SizedBox(height: 12.h),
                AppTextField(
                  label: 'addresses.description'.tr(),
                  hint: 'addresses.description_hint'.tr(),
                  controller: _description,
                  minLines: 3,
                ),
                SizedBox(height: 4.h),
                Pressable(
                  onTap: () => setState(() => _isDefault = !_isDefault),
                  child: Row(
                    children: [
                      Expanded(child: FieldLabel('addresses.set_default'.tr())),
                      Switch.adaptive(
                        value: _isDefault,
                        activeTrackColor: AppColors.primary,
                        onChanged: (v) => setState(() => _isDefault = v),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),
                BlocBuilder<ActionCubit, ActionState>(
                  builder:
                      (context, state) => PrimaryButton(
                        label: 'addresses.save'.tr(),
                        loading: state.isLoading,
                        onTap: _save,
                      ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A saved location; the default one has a brand border and a "Default"
/// tag. Tap for its actions.
class _AddressCard extends StatelessWidget {
  final AddressModel address;
  final VoidCallback onTap;

  const _AddressCard({required this.address, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: Container(
        width: 231.5.w,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          color: AppColors.white,
          border: Border.all(
            color:
                address.isDefault ? AppColors.primary : AppColors.fieldBorder,
          ),
          borderRadius: BorderRadius.circular(5.w),
        ),
        child: Row(
          children: [
            Container(
              width: 47.w,
              height: 47.w,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.iconCircle,
                shape: BoxShape.circle,
              ),
              child: AppIcon(AppAssets.mapPin, size: 18.8),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          address.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.roboto(
                            14,
                            weight: FontWeight.w600,
                            color: AppColors.secondary,
                          ),
                        ),
                      ),
                      if (address.isDefault) ...[
                        SizedBox(width: 6.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6.w,
                            vertical: 1.w,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryTint,
                            borderRadius: BorderRadius.circular(8.w),
                          ),
                          child: Text(
                            'addresses.default'.tr(),
                            style: AppTextStyles.roboto(
                              10,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 4.w),
                  Text(
                    address.details,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.roboto(12, color: AppColors.statValue),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
