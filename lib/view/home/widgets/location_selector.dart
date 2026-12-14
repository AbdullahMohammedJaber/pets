import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:pets/core/data/response/profile/profile_model.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/core/user_case_state/user_case_state.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/message_flash.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/storge/storge.dart';
import 'package:pets/util/storge/storge_key.dart';
import 'package:pets/util/widgets/app_icon.dart';
import 'package:pets/util/widgets/app_select_field.dart';
import 'package:pets/view/profile/addresses_page.dart';

/// "📍 Select Your Location ⌄" on Home: picks one of the saved addresses,
/// making it the backend's default, or opens Addresses to add one. The last
/// name is cached so it shows before the addresses load.
class LocationSelector extends StatefulWidget {
  const LocationSelector({super.key});

  @override
  State<LocationSelector> createState() => _LocationSelectorState();
}

class _LocationSelectorState extends State<LocationSelector> {
  String? _name = AppStorage.read<String>(StorageKeys.selectedLocation);
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _showDefault();
  }

  /// The backend's default address may differ from the cached name, e.g.
  /// when it was changed on another device.
  Future<void> _showDefault() async {
    final result = await UserCaseState().profileUseCase.getAddresses();
    final addresses = result.data;
    if (!mounted || !result.isSuccess || addresses == null) return;
    final current =
        addresses.where((a) => a.isDefault).firstOrNull ??
        addresses.firstOrNull;
    await _remember(current?.name);
  }

  Future<void> _remember(String? name) async {
    if (name == null) {
      await AppStorage.remove(StorageKeys.selectedLocation);
    } else {
      await AppStorage.write(StorageKeys.selectedLocation, name);
    }
    if (mounted) setState(() => _name = name);
  }

  Future<void> _pick() async {
    if (_busy) return;
    _busy = true;
    showBoatToast();
    final result = await UserCaseState().profileUseCase.getAddresses();
    closeAllLoading();
    _busy = false;
    if (!mounted) return;
    final addresses = result.data ?? const <AddressModel>[];
    if (addresses.isEmpty) {
      To(context, const AddressesPage());
      return;
    }
    final picked = await showPickerSheet<AddressModel>(
      context,
      title: 'home.select_location'.tr(),
      items: addresses,
      itemLabel: (a) => '${a.name} · ${a.details}',
      selected: addresses.where((a) => a.isDefault).firstOrNull,
    );
    if (picked == null || picked.isDefault) return;
    final previous = _name;
    await _remember(picked.name);
    final saved = await UserCaseState().profileUseCase.setDefaultAddress(
      picked.id,
    );
    if (!saved.isSuccess) {
      await _remember(previous);
      showMessage(failureMessage(saved), value: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Pressable(
        onTap: _pick,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(AppAssets.mapPin, size: 30, color: AppColors.white),
            SizedBox(width: 4.w),
            Flexible(
              child: Text(
                _name ?? 'home.select_location'.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.roboto(
                  16,
                  weight: FontWeight.w500,
                  color: AppColors.white,
                ),
              ),
            ),
            SizedBox(width: 4.w),
            const AppChevron(down: true, size: 12, color: AppColors.white),
          ],
        ),
      ),
    );
  }
}
