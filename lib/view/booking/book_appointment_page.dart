import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/request/booking/booking_request.dart';
import 'package:pets/core/data/response/pet/pet_model.dart';
import 'package:pets/core/data/response/provider/provider_model.dart';
import 'package:pets/core/data/response/booking/booking_model.dart';
import 'package:pets/managment/booking/bookings_cubit.dart';
import 'package:pets/managment/pets/pets_cubit.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/message_flash.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/route.dart';
import 'package:pets/util/widgets/app_card.dart';
import 'package:pets/util/widgets/app_icon.dart';
import 'package:pets/util/widgets/app_image.dart';
import 'package:pets/util/widgets/app_select_field.dart';
import 'package:pets/util/widgets/app_text_field.dart';
import 'package:pets/util/widgets/load_on_open.dart';
import 'package:pets/util/widgets/location_map.dart';
import 'package:pets/util/widgets/page_scaffold.dart';
import 'package:pets/util/widgets/primary_button.dart';
import 'package:pets/view/booking/booking_summary_page.dart';
import 'package:pets/view/booking/widgets/booking_widgets.dart';
import 'package:pets/view/pets/add_pet_page.dart';
import 'package:pets/view/pets/widgets/pet_widgets.dart';

class BookAppointmentPage extends StatelessWidget {
  final ProviderModel provider;

  const BookAppointmentPage({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AvailableTimesCubit(),
      // The pet picker lists the user's pets.
      child: LoadOnOpen(
        onOpen: (context) => context.read<PetsCubit>().load(),
        child: _BookAppointmentView(provider: provider),
      ),
    );
  }
}

class _BookAppointmentView extends StatefulWidget {
  final ProviderModel provider;

  const _BookAppointmentView({required this.provider});

  @override
  State<_BookAppointmentView> createState() => _BookAppointmentViewState();
}

/// The free times come from `available-times` once a branch, a service and
/// a specialist are picked, and again whenever one of them or the day
/// changes.
class _BookAppointmentViewState extends State<_BookAppointmentView> {
  late final ProviderModel p = widget.provider;
  PetModel? _pet;
  late Branch? _branch = p.branches.length == 1 ? p.branches.first : null;
  ProviderService? _service;
  TeamMember? _specialist;
  DateTime _day = today;
  TimeSlot? _time;

  bool get _hasPicks =>
      _branch != null && _service != null && _specialist != null;

  /// Null until all picks are made, or when they don't carry backend ids
  /// (providers still come from mock data).
  AvailableTimesQuery? get _query =>
      _hasPicks
          ? AvailableTimesQuery.of(
            branch: _branch!,
            service: _service!,
            specialist: _specialist!,
            day: _day,
          )
          : null;

  /// What to show instead of the times, if anything.
  String? get _timesHint {
    if (!_hasPicks) return 'booking.pick_first'.tr();
    if (_query == null) return 'booking.provider_unavailable'.tr();
    return null;
  }

  /// Re-reads the free times after one of the picks changed.
  void _pick(VoidCallback change) {
    setState(() {
      change();
      _time = null;
    });
    context.read<AvailableTimesCubit>().loadFor(_query);
  }

  void _confirm() {
    String? error;
    if (_pet == null) {
      error = 'booking.validation.pet';
    } else if (_branch == null) {
      error = 'booking.validation.branch';
    } else if (_service == null) {
      error = 'booking.validation.service';
    } else if (_specialist == null) {
      error = 'booking.validation.specialist';
    } else if (_time == null) {
      error = 'booking.validation.time';
    }
    if (error != null) {
      showMessage(error.tr(), value: false);
      return;
    }
    To(
      context,
      BookingSummaryPage(
        request: BookingRequest(
          provider: p,
          pet: _pet!,
          branch: _branch!,
          service: _service!,
          specialist: _specialist!,
          appointment: atSlot(_day, _time!),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pets = context.watch<PetsCubit>().state.pets;
    _pet ??= pets.length == 1 ? pets.first : null;
    final times = context.watch<AvailableTimesCubit>().state;

    return PageScaffold(
      title: 'booking.title'.tr(),
      horizontalPadding: 22,
      body: StaggeredColumn(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        offsetY: 16,
        children: [
          _ProviderSummary(provider: p, branch: _branch),
          SizedBox(height: 12.h),
          FieldLabel('booking.choose_pet'.tr()),
          SizedBox(height: 5.h),
          _PetChoices(
            pets: pets,
            selected: _pet,
            onSelect: (pet) => setState(() => _pet = pet),
          ),
          SizedBox(height: 12.h),
          AppSelectField<Branch>(
            label: 'booking.branch'.tr(),
            hint: 'booking.branch_hint'.tr(),
            value: _branch,
            items: p.branches,
            itemLabel: (b) => b.name,
            onChanged: (b) => _pick(() => _branch = b),
          ),
          SizedBox(height: 12.h),
          AppSelectField<ProviderService>(
            label: 'booking.service'.tr(),
            hint: 'booking.service_hint'.tr(),
            value: _service,
            items: p.services,
            itemLabel: (s) => '${s.name} · ${formatPrice(s.price)}',
            onChanged: (s) => _pick(() => _service = s),
          ),
          SizedBox(height: 12.h),
          AppSelectField<TeamMember>(
            label: 'booking.specialist'.tr(),
            hint: 'booking.specialist_hint'.tr(),
            value: _specialist,
            items: p.team,
            itemLabel: (t) => t.name,
            onChanged: (t) => _pick(() => _specialist = t),
          ),
          SizedBox(height: 12.h),
          FieldLabel('booking.date_time'.tr()),
          SizedBox(height: 8.h),
          DayStrip(
            first: today,
            selected: _day,
            onSelect: (d) => _pick(() => _day = d),
          ),
          SizedBox(height: 8.h),
          TimeSlots(
            day: _day,
            state: times,
            selected: _time,
            onSelect: (t) => setState(() => _time = t),
            onRetry: context.read<AvailableTimesCubit>().load,
            hint: _timesHint,
          ),
          SizedBox(height: 24.h),
          PrimaryButton(label: 'booking.confirm'.tr(), onTap: _confirm),
        ],
      ),
    );
  }
}

/// The clinic with a map of the picked branch (the first one until a pick),
/// or its logo when no branch has coordinates.
class _ProviderSummary extends StatelessWidget {
  final ProviderModel provider;
  final Branch? branch;

  const _ProviderSummary({required this.provider, this.branch});

  @override
  Widget build(BuildContext context) {
    final shown =
        branch ??
        provider.branches.where((b) => b.latitude != null).firstOrNull;
    final radius = BorderRadius.circular(10.w);
    return AppCard(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 14.w),
      child: Row(
        children: [
          LocationMap.of(
                shown,
                width: 91.w,
                height: 77.w,
                zoom: 14,
                pinSize: 22,
                radius: radius,
              ) ??
              AppImage(
                provider.image,
                width: 91.w,
                height: 77.w,
                radius: radius,
              ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  provider.name,
                  style: AppTextStyles.roboto(
                    14,
                    weight: FontWeight.w500,
                    color: AppColors.secondary,
                  ),
                ),
                SizedBox(height: 4.w),
                Row(
                  children: [
                    AppIcon(AppAssets.mapPin, size: 18),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        branch?.address ?? provider.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.roboto(
                          12,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PetChoices extends StatelessWidget {
  final List<PetModel> pets;
  final PetModel? selected;
  final ValueChanged<PetModel> onSelect;

  const _PetChoices({
    required this.pets,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    Widget box({
      required bool active,
      required Widget child,
      VoidCallback? onTap,
    }) {
      return Pressable(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          width: 173.w,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            color: active ? AppColors.primaryTint : AppColors.white,
            border: Border.all(
              color: active ? AppColors.primary : AppColors.fieldBorder,
            ),
            borderRadius: BorderRadius.circular(5.w),
          ),
          child: child,
        ),
      );
    }

    return SizedBox(
      height: 85.w,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final pet in pets) ...[
            box(
              active: pet.id == selected?.id,
              onTap: () => onSelect(pet),
              child: Row(
                children: [
                  Container(
                    width: 60.w,
                    height: 60.w,
                    clipBehavior: Clip.antiAlias,
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                    ),
                    child: PetPhoto(pet, width: 60.w, height: 60.w),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pet.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.roboto(
                            16,
                            weight: FontWeight.w500,
                            color: AppColors.secondary,
                          ),
                        ),
                        SizedBox(height: 4.w),
                        Text(
                          pet.lineage.isEmpty ? pet.type.name : pet.lineage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.roboto(
                            12,
                            color: AppColors.statValue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 4.w),
          ],
          box(
            active: false,
            onTap: () => To(context, const AddPetPage()),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppIcon(AppAssets.plus, color: AppColors.primary),
                SizedBox(width: 8.w),
                Text(
                  'booking.add_pet'.tr(),
                  style: AppTextStyles.roboto(14, color: AppColors.primary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
