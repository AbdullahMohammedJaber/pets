import 'dart:async';

import 'package:cherry_toast/cherry_toast.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pets/core/data/response/notification/notification_model.dart';
import 'package:pets/core/server/realtime/realtime.dart';
import 'package:pets/managment/auth/helper_auth.dart';
import 'package:pets/managment/notifications/notifications_cubits.dart';
import 'package:pets/util/animation/app_animations.dart';
import 'package:pets/util/widgets/guest_views.dart';
import 'package:pets/util/constants/app_assets.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/constants/app_text_styles.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/widgets/app_icon.dart';
import 'package:pets/view/bookings/bookings_page.dart';
import 'package:pets/view/home/home_page.dart';
import 'package:pets/view/messages/messages_page.dart';
import 'package:pets/view/notifications/notifications_page.dart';
import 'package:pets/view/profile/profile_page.dart';

enum MainTab { home, notifications, bookings, messages, profile }

/// The selected bottom-navigation tab. Any screen can switch tabs with
/// `MainTabs.current.value = MainTab.home`.
class MainTabs {
  MainTabs._();

  static final ValueNotifier<MainTab> current = ValueNotifier(MainTab.home);
}

/// The signed-in app: the five tabs and the bottom navigation. Only the
/// selected tab is built: each tab loads its own data when it's opened, and
/// again every time it's opened after that, so it's always fresh.
class MainShell extends StatefulWidget {
  final MainTab initialTab;

  const MainShell({super.key, this.initialTab = MainTab.home});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  StreamSubscription<NotificationModel>? _liveNotifications;

  @override
  void initState() {
    super.initState();
    MainTabs.current.value = widget.initialTab;
    MainTabs.current.addListener(_onTab);
    // Live chat and notifications while signed in. Signing out (or an
    // expired session) removes this shell, which disconnects them.
    unawaited(Realtime.instance.connect());
    _liveNotifications = Realtime.instance.notifications.listen(
      _onNotification,
    );
  }

  @override
  void dispose() {
    MainTabs.current.removeListener(_onTab);
    _liveNotifications?.cancel();
    unawaited(Realtime.instance.disconnect());
    super.dispose();
  }

  void _onTab() => setState(() {});

  void _onNotification(NotificationModel notification) {
    if (!mounted) return;
    context.read<UnreadNotificationsCubit>().load();
    // The open Notifications tab adds it to its list instead.
    if (MainTabs.current.value == MainTab.notifications) return;
    CherryToast.info(
      title: Text(
        notification.title,
        style: AppTextStyles.roboto(14, weight: FontWeight.w500),
      ),
      description:
          notification.body.isEmpty
              ? null
              : Text(notification.body, style: AppTextStyles.roboto(12)),
    ).show(context);
  }

  Widget _page(MainTab tab) {
    if (tab != MainTabs.current.value) return const SizedBox.shrink();
    // A guest only browses Home (services and clinics); every other tab
    // needs an account.
    if (HelperAuth.isGuest && tab != MainTab.home) {
      return const GuestTabView();
    }
    return switch (tab) {
      MainTab.home => const HomePage(),
      MainTab.notifications => const NotificationsPage(),
      MainTab.bookings => const BookingsPage(),
      MainTab.messages => const MessagesPage(),
      MainTab.profile => const ProfilePage(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final tab = MainTabs.current.value;
    return PopScope(
      // Back on another tab returns Home before leaving the app.
      canPop: tab == MainTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) MainTabs.current.value = MainTab.home;
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: FadeIndexedStack(
          index: tab.index,
          children: [for (final t in MainTab.values) _page(t)],
        ),
        bottomNavigationBar: _BottomNav(
          current: tab,
          onTap: (t) => MainTabs.current.value = t,
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final MainTab current;
  final ValueChanged<MainTab> onTap;

  const _BottomNav({required this.current, required this.onTap});

  static const _icons = {
    MainTab.home: AppAssets.navHome,
    MainTab.notifications: AppAssets.bell,
    MainTab.bookings: AppAssets.navBookings,
    MainTab.messages: AppAssets.navMessages,
    MainTab.profile: AppAssets.navProfile,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(12.w)),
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
        child: SizedBox(
          height: 64.w,
          child: Row(
            children: [
              for (final tab in MainTab.values)
                Expanded(
                  child: Pressable(
                    onTap: () => onTap(tab),
                    child: _NavItem(
                      icon: _icons[tab]!,
                      label: 'nav.${tab.name}'.tr(),
                      active: tab == current,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String icon;
  final String label;
  final bool active;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.grey700;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AnimatedScale(
          scale: active ? 1.08 : 1,
          duration: AppMotion.fast,
          child: AppIcon(icon, color: color),
        ),
        SizedBox(height: 4.w),
        AnimatedDefaultTextStyle(
          duration: AppMotion.fast,
          style: AppTextStyles.roboto(12, color: color),
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
