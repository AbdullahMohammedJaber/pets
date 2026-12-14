import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/request/provider/search_filters.dart';
import 'package:pets/core/data/response/pet/pet_model.dart';
import 'package:pets/core/data/response/provider/city_model.dart';
import 'package:pets/core/data/response/provider/provider_model.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/managment/pets/pets_cubit.dart';
import 'package:pets/managment/provider/provider_cubits.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/app_back_button.dart';
import 'package:pets/util/widgets/app_icon.dart';
import 'package:pets/util/widgets/app_image.dart';
import 'package:pets/util/widgets/app_select_field.dart';
import 'package:pets/util/widgets/app_text_field.dart';
import 'package:pets/util/widgets/load_on_open.dart';
import 'package:pets/util/widgets/primary_button.dart';
import 'package:pets/util/widgets/state_views.dart';
import 'package:pets/view/pets/widgets/pet_type_picker.dart';

/// Highest price the range slider offers.
const double maxFilterPrice = 500;

/// The filters sheet. Opened with [To]/[Navigator.push] it returns the chosen
/// [SearchFilters] (or nothing when closed). Service types, pet types and
/// cities come from the app-wide lookup cubits: fetched the first time only,
/// then shown instantly on every later visit.
class FiltersPage extends StatelessWidget {
  final SearchFilters initial;

  const FiltersPage({super.key, this.initial = const SearchFilters()});

  @override
  Widget build(BuildContext context) {
    return LoadOnOpen(
      onOpen: (context) {
        context.read<CategoriesCubit>().ensureLoaded();
        context.read<PetTypesCubit>().ensureLoaded();
        context.read<CitiesCubit>().ensureLoaded();
      },
      child: _FiltersView(initial: initial),
    );
  }
}

class _FiltersView extends StatefulWidget {
  final SearchFilters initial;

  const _FiltersView({required this.initial});

  @override
  State<_FiltersView> createState() => _FiltersViewState();
}

class _FiltersViewState extends State<_FiltersView> {
  late SortBy? _sort = widget.initial.sortBy;
  late ServiceCategory? _category = widget.initial.category;
  late PetTypeModel? _petType = widget.initial.petType;
  late CityModel? _city = widget.initial.city;
  late RangeValues _price = RangeValues(
    widget.initial.minPrice ?? 0,
    widget.initial.maxPrice ?? maxFilterPrice,
  );
  late final _min = TextEditingController(text: _fmt(_price.start));
  late final _max = TextEditingController(text: _fmt(_price.end));
  late double? _rating = widget.initial.minRating;
  late DateTime? _date = widget.initial.date;
  late TimeOfDay? _time = widget.initial.time;

  static String _fmt(double v) => v.round().toString();

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _sort = null;
      _category = null;
      _petType = null;
      _city = null;
      _price = const RangeValues(0, maxFilterPrice);
      _min.text = _fmt(0);
      _max.text = _fmt(maxFilterPrice);
      _rating = null;
      _date = null;
      _time = null;
    });
  }

  void _apply() {
    Navigator.pop(
      context,
      SearchFilters(
        query: widget.initial.query,
        category: _category,
        sortBy: _sort,
        petType: _petType,
        city: _city,
        minPrice: _price.start > 0 ? _price.start : null,
        maxPrice: _price.end < maxFilterPrice ? _price.end : null,
        minRating: _rating,
        date: _date,
        time: _time,
      ),
    );
  }

  void _typedPrice() {
    final min = double.tryParse(_min.text) ?? 0;
    final max = double.tryParse(_max.text) ?? maxFilterPrice;
    final start = min.clamp(0, maxFilterPrice).toDouble();
    final end = max.clamp(start, maxFilterPrice).toDouble();
    setState(() => _price = RangeValues(start, end));
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) setState(() => _time = picked);
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: const Color(0x992A2A2A),
      body: Padding(
        padding: EdgeInsets.only(top: topInset + 20.h),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30.w)),
          ),
          child: Column(
            children: [
              _header(),
              const Divider(height: 1, color: AppColors.fieldBorder),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    25.w,
                    20.h,
                    25.w,
                    24.h + MediaQuery.paddingOf(context).bottom,
                  ),
                  child: ContentWidth(child: _form()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: EdgeInsets.fromLTRB(25.w, 30.h, 25.w, 24.h),
      child: SizedBox(
        height: 28.w,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppBackButton(),
            ),
            Text(
              'filters.title'.tr(),
              style: AppTextStyles.roboto(18, weight: FontWeight.w600),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Pressable(
                onTap: _reset,
                child: Text(
                  'filters.reset'.tr(),
                  style: AppTextStyles.roboto(14, color: AppColors.primary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, Widget child) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [FieldLabel(title, size: 16), SizedBox(height: 8.h), child],
      ),
    );
  }

  Widget _form() {
    final language = context.locale.languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _section(
          'filters.sort_by'.tr(),
          _Grid(
            children: [
              for (final sort in SortBy.values)
                _OptionBox(
                  label: sort.labelKey.tr(),
                  selected: _sort == sort,
                  onTap:
                      () => setState(() => _sort = _sort == sort ? null : sort),
                ),
            ],
          ),
        ),
        _Lookup<CategoriesCubit, ServiceCategory>(
          height: 109.w,
          builder:
              (categories) => _section(
                'filters.service_type'.tr(),
                SizedBox(
                  height: 109.w,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => SizedBox(width: 8.w),
                    itemBuilder: (context, i) {
                      final category = categories[i];
                      final selected = category.id == _category?.id;
                      return _CategoryTile(
                        category: category,
                        selected: selected,
                        onTap:
                            () => setState(
                              () => _category = selected ? null : category,
                            ),
                      );
                    },
                  ),
                ),
              ),
        ),
        _Lookup<PetTypesCubit, PetTypeModel>(
          height: 78.w,
          builder:
              (types) => _section(
                'filters.pet_type'.tr(),
                PetTypePicker<PetTypeModel>(
                  types: types,
                  // Matched by id: the chosen type may come from an older list.
                  selected: {
                    for (final t in types)
                      if (t.id == _petType?.id) t,
                  },
                  imageOf: (type) => type.icon,
                  labelOf: (type) => type.name,
                  onTap:
                      (type) => setState(
                        () => _petType = type.id == _petType?.id ? null : type,
                      ),
                ),
              ),
        ),
        _Lookup<CitiesCubit, CityModel>(
          height: 52.w,
          builder:
              (cities) => _section(
                'filters.city'.tr(),
                AppSelectField<CityModel>(
                  hint: 'filters.city_hint'.tr(),
                  value: cities.where((c) => c.id == _city?.id).firstOrNull,
                  items: cities,
                  itemLabel: (c) => c.name(language),
                  onChanged: (c) => setState(() => _city = c),
                ),
              ),
        ),
        _section(
          'filters.price_range'.tr(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'filters.min'.tr(),
                      hint: '0\$',
                      controller: _min,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => _typedPrice(),
                      suffix: _currency(),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: AppTextField(
                      label: 'filters.max'.tr(),
                      hint: '${_fmt(maxFilterPrice)}\$',
                      controller: _max,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => _typedPrice(),
                      suffix: _currency(),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              _PriceSlider(
                values: _price,
                onChanged:
                    (v) => setState(() {
                      _price = v;
                      _min.text = _fmt(v.start);
                      _max.text = _fmt(v.end);
                    }),
              ),
            ],
          ),
        ),
        _section(
          'filters.rating'.tr(),
          SizedBox(
            height: 52.w,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final rating in const <double?>[null, 3, 4, 4.5]) ...[
                  _RatingChip(
                    rating: rating,
                    selected: _rating == rating,
                    onTap: () => setState(() => _rating = rating),
                  ),
                  SizedBox(width: 8.w),
                ],
              ],
            ),
          ),
        ),
        _section(
          'filters.date_time'.tr(),
          Row(
            children: [
              Expanded(
                child: _PickerField(
                  label: 'filters.date'.tr(),
                  icon: AppAssets.calendarEvent,
                  text:
                      _date == null
                          ? null
                          : DateFormat.yMMMd(language).format(_date!),
                  hint: 'filters.select_date'.tr(),
                  onTap: _pickDate,
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: _PickerField(
                  label: 'filters.time'.tr(),
                  icon: AppAssets.clock,
                  text: _time?.format(context),
                  hint: 'filters.select_time'.tr(),
                  onTap: _pickTime,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 8.h),
        PrimaryButton(label: 'filters.apply'.tr(), onTap: _apply),
      ],
    );
  }

  Widget _currency() =>
      Text('\$', style: AppTextStyles.roboto(14, color: AppColors.grey700));
}

/// A filter section fed by a backend list ([C] loads it): a spinner while
/// loading, a retry line on failure, nothing when the list is empty.
class _Lookup<C extends DataCubit<List<T>>, T> extends StatelessWidget {
  final double height;
  final Widget Function(List<T> items) builder;

  const _Lookup({required this.height, required this.builder});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<C, DataState<List<T>>>(
      // A background reload (e.g. Home's pull to refresh) keeps the list;
      // only rebuild when what's shown changes.
      buildWhen:
          (a, b) =>
              a.data != b.data || (b.data == null && a.status != b.status),
      builder: (context, state) {
        final items = state.data;
        if (items != null) {
          return items.isEmpty ? const SizedBox.shrink() : builder(items);
        }
        return Padding(
          padding: EdgeInsets.only(bottom: 16.h),
          child: SizedBox(
            height: height,
            child:
                state.isFailure
                    ? Pressable(
                      onTap: context.read<C>().load,
                      child: Center(
                        child: Text(
                          'filters.load_error'.tr(),
                          textAlign: TextAlign.center,
                          style: AppTextStyles.roboto(
                            12,
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    )
                    : const LoadingView(),
          ),
        );
      },
    );
  }
}

/// A service category of the backend: its icon over its name.
class _CategoryTile extends StatelessWidget {
  final ServiceCategory category;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        width: 76.59.w,
        padding: EdgeInsets.fromLTRB(6.w, 11.42.w, 6.w, 6.w),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryTint : AppColors.white,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.fieldBorder,
            width: 0.76,
          ),
          borderRadius: BorderRadius.circular(7.14.w),
        ),
        child: Column(
          children: [
            AppImage(
              category.image,
              width: 61.42.w,
              height: 61.42.w,
              fit: BoxFit.contain,
              fallback: AppIcon(AppAssets.paw, size: 32),
            ),
            SizedBox(height: 2.85.w),
            Text(
              category.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.roboto(
                8.56,
                color: AppColors.secondary,
                lineHeight: 10.04,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Two equal columns of option boxes.
class _Grid extends StatelessWidget {
  final List<Widget> children;

  const _Grid({required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < children.length; i += 2) ...[
          if (i > 0) SizedBox(height: 8.w),
          Row(
            children: [
              Expanded(child: children[i]),
              SizedBox(width: 8.w),
              Expanded(
                child:
                    i + 1 < children.length
                        ? children[i + 1]
                        : const SizedBox(),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// A selectable box styled like an input; filled with the brand color when
/// selected.
class _OptionBox extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? leading;

  const _OptionBox({
    required this.label,
    required this.selected,
    required this.onTap,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.white : AppColors.grey700;
    return Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        height: 52.w,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.white,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.fieldBorder,
          ),
          borderRadius: BorderRadius.circular(5.w),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[leading!, SizedBox(width: 4.w)],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.roboto(14, color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingChip extends StatelessWidget {
  final double? rating;
  final bool selected;
  final VoidCallback onTap;

  const _RatingChip({
    required this.rating,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 105.w,
      child: _OptionBox(
        label:
            rating == null
                ? 'filters.any'.tr()
                : '+${rating!.toStringAsFixed(1)}',
        selected: selected,
        onTap: onTap,
        leading: AppIcon(
          AppAssets.star,
          size: 18,
          color: selected ? AppColors.white : null,
        ),
      ),
    );
  }
}

/// The 0–500$ range slider with each end's value under its thumb.
class _PriceSlider extends StatelessWidget {
  final RangeValues values;
  final ValueChanged<RangeValues> onChanged;

  const _PriceSlider({required this.values, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final label = AppTextStyles.roboto(14, color: AppColors.grey700);
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.grey300,
            thumbColor: AppColors.primary,
            overlayColor: AppColors.primary.withValues(alpha: 0.12),
            rangeThumbShape: const RoundRangeSliderThumbShape(
              enabledThumbRadius: 8,
              elevation: 0,
            ),
            rangeTrackShape: const RoundedRectRangeSliderTrackShape(),
            padding: EdgeInsets.zero,
          ),
          child: SizedBox(
            height: 20,
            child: RangeSlider(
              values: values,
              min: 0,
              max: maxFilterPrice,
              divisions: maxFilterPrice ~/ 5,
              onChanged: onChanged,
            ),
          ),
        ),
        SizedBox(height: 8.h),
        LayoutBuilder(
          builder: (context, c) {
            final rtl = Directionality.of(context) == TextDirection.rtl;
            double pos(double v) {
              final f = v / maxFilterPrice;
              return (rtl ? 1 - f : f) * c.maxWidth;
            }

            return SizedBox(
              height: 18,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (final v in [values.start, values.end])
                    Positioned(
                      left: (pos(v) - 20).clamp(0, c.maxWidth - 40),
                      width: 40,
                      child: Text(
                        '${v.round()}\$',
                        textAlign: TextAlign.center,
                        style: label,
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

/// A read-only field with a leading icon that opens a date/time picker.
class _PickerField extends StatefulWidget {
  final String label;
  final String icon;
  final String? text;
  final String hint;
  final VoidCallback onTap;

  const _PickerField({
    required this.label,
    required this.icon,
    required this.text,
    required this.hint,
    required this.onTap,
  });

  @override
  State<_PickerField> createState() => _PickerFieldState();
}

class _PickerFieldState extends State<_PickerField> {
  late final _controller = TextEditingController(text: widget.text);

  @override
  void didUpdateWidget(covariant _PickerField oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.text = widget.text ?? '';
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: widget.label,
      hint: widget.hint,
      controller: _controller,
      readOnly: true,
      onTap: widget.onTap,
      prefix: AppIcon(widget.icon, size: 24, color: AppColors.grey700),
    );
  }
}

/// Opens the filters as a sheet over the current page; returns the applied
/// filters, or null when closed.
Future<SearchFilters?> openFilters(
  BuildContext context, {
  SearchFilters initial = const SearchFilters(),
}) {
  return Navigator.of(context).push<SearchFilters>(
    PageRouteBuilder(
      opaque: false,
      transitionDuration: AppMotion.slow,
      reverseTransitionDuration: AppMotion.medium,
      pageBuilder: (_, __, ___) => FiltersPage(initial: initial),
      transitionsBuilder: (context, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: AppMotion.enter,
          reverseCurve: AppMotion.exit,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.15),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    ),
  );
}
