import 'dart:async';

import 'package:bot_toast/bot_toast.dart';
import 'package:device_preview/device_preview.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pets/core/server/dio_helper.dart';
import 'package:pets/core/server/servise.dart';
import 'package:pets/core/user_case_state/user_case_state.dart';
import 'package:pets/managment/booking/bookings_cubit.dart';
import 'package:pets/managment/notifications/notifications_cubits.dart';
import 'package:pets/managment/pets/pets_cubit.dart';
import 'package:pets/managment/profile/profile_cubits.dart';
import 'package:pets/managment/provider/provider_cubits.dart';
import 'package:pets/util/NavigatorObserver/Navigator_observe.dart';
import 'package:pets/util/animation/app_page_transitions.dart';
import 'package:pets/util/constants/app_colors.dart';
import 'package:pets/util/fcm/fcm.dart';
import 'package:pets/util/responsive.dart';
import 'package:pets/util/restart_app.dart';
import 'package:pets/util/route.dart';
import 'package:pets/view/main/main_shell.dart';
import 'package:pets/view/splash/splash_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Firebase project `petlyproject`; if it can't start, the app runs
  // without push notifications.
  if (await initFirebase()) {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }

  await GetStorage.init();
  await EasyLocalization.ensureInitialized();

  // An expired session continues as a guest, like a logout.
  DioClient.onSessionExpired = () {
    unawaited(NotificationService().deleteToken());
    toRemoveAll(const MainShell());
  };

  // A rotated token is sent again for the signed-in user.
  NotificationService().onTokenRefresh =
      (token) => UserCaseState().authUseCase.sendPushToken(token);
  // Not awaited: the permission prompt shouldn't hold the first frame.
  unawaited(NotificationService().init());

  runApp(
    EasyLocalization(
      // The app is English only.
      supportedLocales: const [Locale('en')],
      path: 'assets/language',
      fallbackLocale: const Locale('en'),
      startLocale: const Locale('en'),
      // Ignore a language saved by older builds (which offered Arabic).
      saveLocale: false,
      // Device preview frames the app in different phones/tablets for
      // design testing; debug builds only.
      child: DevicePreview(
        // Never in store builds (release), nor in store screenshots.
        enabled: !kReleaseMode && !storeDemo,
        // Restarted on a language change so every screen and cubit is
        // rebuilt in the new language.
        builder: (_) => RestartApp(
          // Data shared across screens; loaded by the main shell after sign in.
          child: MultiBlocProvider(
            providers: [
              BlocProvider(create: (_) => PetsCubit()),
              BlocProvider(create: (_) => BookingsCubit()),
              BlocProvider(create: (_) => ProfileCubit()),
              BlocProvider(create: (_) => UnreadNotificationsCubit()),
              // Lookups fetched once (see `DataCubit.ensureLoaded`) and shared
              // by Home, Filters and the pet form.
              BlocProvider(create: (_) => CategoriesCubit()),
              BlocProvider(create: (_) => PetTypesCubit()),
              BlocProvider(create: (_) => CitiesCubit()),
            ],
            child: const MyApp(),
          ),
        ),
      ),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final botToastBuilder = BotToastInit();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'app_name'.tr(),
      debugShowCheckedModeBanner: false,
      navigatorKey: NavigationService.navigatorKey,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
        ),
        scaffoldBackgroundColor: AppColors.background,
        textTheme: GoogleFonts.robotoTextTheme(),
        pageTransitionsTheme: PageTransitionsTheme(
          builders: {
            for (final platform in TargetPlatform.values)
              platform: const AppPageTransitionsBuilder(),
          },
        ),
      ),
      navigatorObservers: [BotToastNavigatorObserver()],
      home: const SplashPage(),
      locale: context.locale,
      supportedLocales: context.supportedLocales,
      localizationsDelegates: context.localizationDelegates,
      builder: (context, child) {
        // Scale factors for `.w` / `.h` / `.sp`, updated whenever the window
        // size changes.
        child = DevicePreview.appBuilder(context, child);
        Responsive.init(context);
        child = botToastBuilder(context, child);
        return MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(1.0)),
          child: child,
        );
      },
    );
  }
}
