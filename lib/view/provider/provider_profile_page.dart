import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pets/core/data/response/pet/pet_model.dart';
import 'package:pets/core/data/response/provider/provider_model.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/managment/provider/provider_cubits.dart';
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
import 'package:pets/util/widgets/guest_views.dart';
import 'package:pets/util/widgets/location_map.dart';
import 'package:pets/util/widgets/primary_button.dart';
import 'package:pets/util/widgets/state_views.dart';
import 'package:pets/view/booking/book_appointment_page.dart';
import 'package:pets/view/messages/chat_page.dart';
import 'package:pets/view/search/search_page.dart';

class ProviderProfilePage extends StatelessWidget {
  final String providerId;

  const ProviderProfilePage({super.key, required this.providerId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProviderCubit(providerId)..load(),
      child: BlocBuilder<ProviderCubit, DataState<ProviderModel>>(
        builder: (context, state) {
          final provider = state.data;
          return Scaffold(
            backgroundColor: AppColors.white,
            body:
                provider == null
                    ? SafeArea(
                      child: Column(
                        children: [
                          const Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: _BackCircle(),
                          ),
                          Expanded(
                            child:
                                state.isFailure
                                    ? ErrorView(
                                      message: state.message,
                                      onRetry:
                                          context.read<ProviderCubit>().load,
                                    )
                                    : const LoadingView(),
                          ),
                        ],
                      ),
                    )
                    : _ProviderView(provider: provider),
            bottomNavigationBar:
                provider == null ? null : _BookBar(provider: provider),
          );
        },
      ),
    );
  }
}

class _ProviderView extends StatelessWidget {
  final ProviderModel provider;

  const _ProviderView({required this.provider});

  @override
  Widget build(BuildContext context) {
    final p = provider;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: _Gallery(
            images:
                p.gallery.isNotEmpty
                    ? p.gallery
                    : [if (p.image.isNotEmpty) p.image],
          ),
        ),
        SliverToBoxAdapter(
          child: ContentWidth(
            maxWidth: 640,
            child: StaggeredColumn(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              offsetY: 12,
              children: [
                _Section(child: _Header(provider: p)),
                _Section(child: _ContactCard(provider: p)),
                if (p.about.isNotEmpty)
                  _Section(
                    title: 'provider.about'.tr(),
                    child: _ExpandableText(p.about),
                  ),
                if (p.petsWelcome.isNotEmpty)
                  _Section(
                    title: 'provider.pets_welcome'.tr(),
                    padContent: false,
                    child: SizedBox(
                      height: 55.w,
                      child: ListView.separated(
                        padding: EdgeInsets.symmetric(horizontal: 25.w),
                        scrollDirection: Axis.horizontal,
                        itemCount: p.petsWelcome.length,
                        separatorBuilder: (_, __) => SizedBox(width: 8.95.w),
                        itemBuilder:
                            (_, i) => Container(
                              width: 55.w,
                              padding: EdgeInsets.all(8.8.w),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                border: Border.all(
                                  color: AppColors.fieldBorder,
                                  width: 0.55,
                                ),
                                borderRadius: BorderRadius.circular(5.5.w),
                              ),
                              child: _PetTypeImage(type: p.petsWelcome[i]),
                            ),
                      ),
                    ),
                  ),
                if (p.services.isNotEmpty)
                  _Section(
                    title: 'provider.services'.tr(),
                    child: Column(
                      children: [
                        for (final s in p.services) ...[
                          _ServiceRow(service: s),
                          SizedBox(height: 8.h),
                        ],
                      ],
                    ),
                  ),
                if (p.team.isNotEmpty) _Section(child: _Team(team: p.team)),
                if (p.branches.isNotEmpty)
                  _Section(
                    title: 'provider.branches'.tr(),
                    padContent: false,
                    child: _Carousel(
                      height: 238.w,
                      children: [
                        for (final b in p.branches) _BranchCard(branch: b),
                      ],
                    ),
                  ),
                if (p.reviews.isNotEmpty)
                  _Section(
                    title: 'provider.reviews'.tr(),
                    padContent: false,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 25.w),
                          child: _RatingSummary(provider: p),
                        ),
                        SizedBox(height: 12.h),
                        _Carousel(
                          height: 106.w,
                          children: [
                            for (final r in p.reviews) _ReviewCard(review: r),
                          ],
                        ),
                      ],
                    ),
                  ),
                if (p.policy.isNotEmpty)
                  _Section(
                    title: 'provider.policy'.tr(),
                    divider: false,
                    child: _PolicyBox(text: p.policy),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A block of the profile: optional 18px title, content and the thin rule
/// under it.
class _Section extends StatelessWidget {
  final String? title;
  final Widget child;
  final bool divider;

  /// Horizontal lists scroll edge to edge and pad themselves.
  final bool padContent;

  const _Section({
    this.title,
    required this.child,
    this.divider = true,
    this.padContent = true,
  });

  @override
  Widget build(BuildContext context) {
    final pad = EdgeInsets.symmetric(horizontal: 25.w);
    return Container(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      decoration: BoxDecoration(
        border:
            divider
                ? const Border(
                  bottom: BorderSide(color: Color(0xFFE6E8EB), width: 0.5),
                )
                : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Padding(padding: pad, child: _Title(title!)),
            SizedBox(height: 8.h),
          ],
          padContent ? Padding(padding: pad, child: child) : child,
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  final String text;

  const _Title(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.roboto(
        18,
        weight: FontWeight.w600,
        color: AppColors.secondary,
      ),
    );
  }
}

class _BackCircle extends StatelessWidget {
  const _BackCircle();

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Padding(
      padding: EdgeInsets.all(12.w),
      child: Pressable(
        onTap: () => Navigator.of(context).maybePop(),
        child: Container(
          width: 52.w,
          height: 52.w,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0x262A2A2A),
            shape: BoxShape.circle,
          ),
          child: Transform.flip(
            flipX: rtl,
            child: AppIcon(AppAssets.arrowLeft, color: AppColors.white),
          ),
        ),
      ),
    );
  }
}

/// The cover photos (swipeable) with dots and the back button.
class _Gallery extends StatefulWidget {
  final List<String> images;

  const _Gallery({required this.images});

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    const placeholder = _CoverPlaceholder();
    return SizedBox(
      height: 262.w + MediaQuery.paddingOf(context).top * 0.3,
      child: Stack(
        children: [
          if (images.isEmpty)
            const Positioned.fill(child: placeholder)
          else
            PageView.builder(
              itemCount: images.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder:
                  (_, i) => AppImage(
                    images[i],
                    width: double.infinity,
                    fallback: placeholder,
                  ),
            ),
          PositionedDirectional(
            start: 13.w,
            top: MediaQuery.paddingOf(context).top,
            child: const _BackCircle(),
          ),
          if (images.length > 1)
            Positioned(
              bottom: 11.w,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < images.length; i++)
                    AnimatedContainer(
                      duration: AppMotion.fast,
                      margin: EdgeInsets.symmetric(horizontal: 1.5.w),
                      width: 10.w,
                      height: 10.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            i == _index
                                ? AppColors.white
                                : AppColors.white.withValues(alpha: 0.5),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The cover when the clinic has no photos: the brand tint with the logo.
class _CoverPlaceholder extends StatelessWidget {
  const _CoverPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.primaryTint,
      alignment: Alignment.center,
      child: SvgPicture.asset(AppAssets.logo, width: 120.w),
    );
  }
}

class _Header extends StatelessWidget {
  final ProviderModel provider;

  const _Header({required this.provider});

  @override
  Widget build(BuildContext context) {
    final p = provider;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                p.name,
                style: AppTextStyles.roboto(
                  24,
                  weight: FontWeight.w700,
                  color: AppColors.secondary,
                ),
              ),
            ),
            SizedBox(width: 8.w),
            Padding(
              padding: EdgeInsets.only(top: 7.w),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 11.w,
                    height: 11.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: p.isOpen ? AppColors.open : AppColors.grey300,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    (p.isOpen ? 'provider.open' : 'provider.closed').tr(),
                    style: AppTextStyles.roboto(
                      12,
                      color: p.isOpen ? AppColors.open : AppColors.grey500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (p.address.isNotEmpty) ...[
          SizedBox(height: 8.h),
          Row(
            children: [
              AppIcon(AppAssets.mapPin, color: AppColors.statValue),
              SizedBox(width: 4.w),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    text: p.address,
                    children: [
                      // The backend sends no distance yet.
                      if (p.distanceKm > 0)
                        TextSpan(
                          text:
                              ' (${p.distanceKm.toStringAsFixed(1)}${'provider.km'.tr()})',
                          style: AppTextStyles.roboto(
                            12,
                            color: AppColors.primary,
                          ),
                        ),
                    ],
                  ),
                  style: AppTextStyles.roboto(12, color: AppColors.statValue),
                ),
              ),
            ],
          ),
        ],
        SizedBox(height: 8.h),
        RatingText(
          rating: p.rating,
          count: p.reviewsCount,
          size: 14,
          filledStar: true,
        ),
      ],
    );
  }
}

/// Text clipped to three lines with an inline "read more".
class _ExpandableText extends StatefulWidget {
  final String text;
  final Color color;

  const _ExpandableText(this.text, {this.color = AppColors.statValue});

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.roboto(
      12,
      color: widget.color,
      lineHeight: 14.06,
    );
    return LayoutBuilder(
      builder: (context, c) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: 3,
          textDirection: Directionality.of(context),
        )..layout(maxWidth: c.maxWidth);
        if (!painter.didExceedMaxLines || _open) {
          return Text(widget.text, style: style);
        }
        return Pressable(
          onTap: () => setState(() => _open = true),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.text,
                style: style,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                'provider.read_more'.tr(),
                style: AppTextStyles.roboto(12, color: AppColors.primary),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A welcomed pet type: the backend's icon, else the bundled picture of the
/// same kind ("Dog"), else its name.
class _PetTypeImage extends StatelessWidget {
  final PetTypeModel type;

  const _PetTypeImage({required this.type});

  @override
  Widget build(BuildContext context) {
    final bundled = PetType.fromName(type.name.trim().toLowerCase())?.image;
    return Tooltip(
      message: type.name,
      child: AppImage(
        type.icon ?? bundled,
        fit: BoxFit.contain,
        fallback: Center(
          child: Text(
            type.name,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.roboto(9, color: AppColors.grey700),
          ),
        ),
      ),
    );
  }
}

class _ServiceRow extends StatelessWidget {
  final ProviderService service;

  const _ServiceRow({required this.service});

  String _duration(BuildContext context) {
    final m = service.durationMinutes;
    if (m >= 60 && m % 60 == 0) return '${m ~/ 60} ${'provider.hours'.tr()}';
    return '$m ${'provider.mins'.tr()}';
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.w),
      child: Row(
        children: [
          service.image.isEmpty
              ? SvgPicture.asset(service.type.icon, width: 80.w, height: 80.w)
              : Padding(
                padding: EdgeInsets.all(4.w),
                child: AppImage(
                  service.image,
                  width: 72.w,
                  height: 72.w,
                  radius: BorderRadius.circular(8.w),
                  fallback: SvgPicture.asset(
                    service.type.icon,
                    width: 72.w,
                    height: 72.w,
                  ),
                ),
              ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  style: AppTextStyles.roboto(
                    14,
                    weight: FontWeight.w500,
                    color: AppColors.secondary,
                  ),
                ),
                SizedBox(height: 4.w),
                Row(
                  children: [
                    AppIcon(
                      AppAssets.clock,
                      size: 18,
                      color: AppColors.grey500,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      _duration(context),
                      style: AppTextStyles.roboto(12, color: AppColors.grey500),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Text(
            '\$${service.price.toStringAsFixed(service.price % 1 == 0 ? 0 : 2)}',
            style: AppTextStyles.roboto(
              18,
              weight: FontWeight.w600,
              color: AppColors.primary,
            ),
          ),
          SizedBox(width: 8.w),
        ],
      ),
    );
  }
}

class _Team extends StatefulWidget {
  final List<TeamMember> team;

  const _Team({required this.team});

  @override
  State<_Team> createState() => _TeamState();
}

class _TeamState extends State<_Team> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final shown = _all ? widget.team : widget.team.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: _Title('provider.team'.tr())),
            if (widget.team.length > 3 || !_all)
              Pressable(
                onTap: () => setState(() => _all = !_all),
                child: Text(
                  (_all ? 'provider.view_less' : 'provider.view_all').tr(),
                  style: AppTextStyles.roboto(14, color: AppColors.primary),
                ),
              ),
          ],
        ),
        SizedBox(height: 8.h),
        for (final member in shown) ...[
          AppCard(
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 9.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppImage(
                  member.image,
                  width: 95.w,
                  height: 75.w,
                  radius: BorderRadius.circular(5.w),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        member.name,
                        style: AppTextStyles.roboto(
                          14,
                          weight: FontWeight.w500,
                          color: AppColors.secondary,
                        ),
                      ),
                      SizedBox(height: 4.w),
                      _ExpandableText(member.bio, color: AppColors.grey500),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 8.h),
        ],
      ],
    );
  }
}

/// Cards scrolling sideways, each nearly the screen's width so the next one
/// peeks in.
class _Carousel extends StatelessWidget {
  final double height;
  final List<Widget> children;

  const _Carousel({required this.height, required this.children});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, c) {
          final width = (c.maxWidth - 50.w).clamp(0.0, 400.0);
          return ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: 25.w),
            scrollDirection: Axis.horizontal,
            itemCount: children.length,
            separatorBuilder: (_, __) => SizedBox(width: 8.w),
            itemBuilder: (_, i) => SizedBox(width: width, child: children[i]),
          );
        },
      ),
    );
  }
}

class _BranchCard extends StatelessWidget {
  final Branch branch;

  const _BranchCard({required this.branch});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppIcon(AppAssets.mapPin, size: 30),
              SizedBox(width: 4.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      branch.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.roboto(14),
                    ),
                    Text(
                      branch.address,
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
          SizedBox(height: 10.w),
          Expanded(
            child:
                LocationMap.of(
                  branch,
                  radius: BorderRadius.circular(8.w),
                ) ??
                (branch.mapImage.isEmpty
                    ? Container(
                      decoration: BoxDecoration(
                        color: AppColors.primaryTint,
                        borderRadius: BorderRadius.circular(8.w),
                      ),
                      alignment: Alignment.center,
                      child: AppIcon(AppAssets.mapPin, size: 32),
                    )
                    : Stack(
                      children: [
                        Positioned.fill(child: AppImage(branch.mapImage)),
                        PositionedDirectional(
                          start: 35.w,
                          top: 24.w,
                          child: AppIcon(AppAssets.mapPin, size: 23),
                        ),
                      ],
                    )),
          ),
          SizedBox(height: 10.w),
          for (final h in branch.hours)
            Padding(
              padding: EdgeInsets.only(top: 6.w),
              child: Row(
                children: [
                  Expanded(
                    child: Text(h.days, style: AppTextStyles.roboto(14)),
                  ),
                  Text(
                    h.hours,
                    style: AppTextStyles.roboto(12, color: AppColors.statValue),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  final double rating;
  final double size;

  const _Stars({required this.rating, required this.size});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Padding(
            padding: EdgeInsetsDirectional.only(end: size * 0.2),
            child: AppIcon(
              i <= rating.round() ? AppAssets.starFilled : AppAssets.star,
              size: size,
            ),
          ),
      ],
    );
  }
}

class _RatingSummary extends StatelessWidget {
  final ProviderModel provider;

  const _RatingSummary({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          provider.rating.toStringAsFixed(1),
          style: AppTextStyles.roboto(32, weight: FontWeight.w800),
        ),
        SizedBox(width: 8.w),
        _Stars(rating: provider.rating, size: 20),
        SizedBox(width: 4.w),
        Flexible(
          child: Text(
            '(${provider.reviewsCount} ${'provider.reviews_count'.tr()})',
            style: AppTextStyles.roboto(14, color: AppColors.statValue),
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Review review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 15.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  review.author,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.roboto(
                    14,
                    weight: FontWeight.w500,
                    color: AppColors.secondary,
                  ),
                ),
              ),
              SizedBox(width: 4.w),
              _Stars(rating: review.rating, size: 12),
            ],
          ),
          SizedBox(height: 4.w),
          Expanded(
            child: Text(
              review.text,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.roboto(
                12,
                color: AppColors.grey500,
                lineHeight: 14.06,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PolicyBox extends StatelessWidget {
  final String text;

  const _PolicyBox({required this.text});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.primaryTint,
      borderColor: AppColors.primary,
      padding: EdgeInsets.all(12.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppIcon(AppAssets.info, size: 20),
          SizedBox(height: 4.w),
          Text(
            text,
            style: AppTextStyles.roboto(
              12,
              color: AppColors.grey500,
              lineHeight: 14.06,
            ),
          ),
        ],
      ),
    );
  }
}

/// The white bar pinned at the bottom with "Book Appointment".
class _BookBar extends StatelessWidget {
  final ProviderModel provider;

  const _BookBar({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(26.w, 30.w, 26.w, 30.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.w)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            offset: Offset(0, -2),
            blurRadius: 4,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: ContentWidth(
          child: Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  label: 'provider.book'.tr(),
                  onTap: () async {
                    if (await requireLogin(context) && context.mounted) {
                      To(context, BookAppointmentPage(provider: provider));
                    }
                  },
                ),
              ),
              SizedBox(width: 12.w),
              _ChatCircleButton(provider: provider),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens the chat with [provider]'s account, the same screen Messages opens,
/// so an earlier conversation continues and a new one starts empty.
Future<void> _openChat(BuildContext context, ProviderModel provider) async {
  if (!await requireLogin(context) || !context.mounted) return;
  if (!provider.canChat) {
    showMessage('provider.chat_unavailable'.tr(), value: false);
    return;
  }
  To(
    context,
    ChatPage(title: provider.name, providerProfileId: provider.id),
  );
}

/// The brand-gradient "Have a question?" card under the clinic's header.
class _ContactCard extends StatelessWidget {
  final ProviderModel provider;

  const _ContactCard({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: () => _openChat(context, provider),
      pressedScale: 0.98,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.w),
          gradient: const LinearGradient(
            begin: AlignmentDirectional.centerStart,
            end: AlignmentDirectional.centerEnd,
            colors: [AppColors.primary, Color(0xFF0487A0)],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.25),
              offset: const Offset(0, 6),
              blurRadius: 14,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 46.w,
              height: 46.w,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.white.withValues(alpha: 0.18),
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.35),
                ),
              ),
              child: AppIcon(
                AppAssets.navMessages,
                size: 22,
                color: AppColors.white,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'provider.chat_title'.tr(),
                    style: AppTextStyles.roboto(
                      15,
                      weight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                  SizedBox(height: 2.w),
                  Text(
                    'provider.chat_subtitle'.tr(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.roboto(
                      12,
                      color: AppColors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.w),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'provider.chat_now'.tr(),
                    style: AppTextStyles.roboto(
                      13,
                      weight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  // Material's arrow mirrors itself in Arabic.
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 16.w,
                    color: AppColors.primary,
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

/// The round chat shortcut beside "Book Appointment", always in reach.
class _ChatCircleButton extends StatelessWidget {
  final ProviderModel provider;

  const _ChatCircleButton({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'provider.chat_tooltip'.tr(),
      child: Pressable(
        onTap: () => _openChat(context, provider),
        child: Container(
          width: 52.w,
          height: 52.w,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.iconCircle,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primary, width: 1.2),
          ),
          child: AppIcon(
            AppAssets.navMessages,
            size: 24,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}
