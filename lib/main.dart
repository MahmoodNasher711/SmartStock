import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smartstock/data/repository/repository.dart';
import 'package:smartstock/domain/cubit/client_cubit.dart';
import 'package:smartstock/domain/cubit/product_cubit.dart';
import 'package:smartstock/domain/cubit/theme_cubit.dart';
import 'package:smartstock/domain/cubit/auth_cubit.dart';
import 'package:smartstock/domain/cubit/notification_cubit.dart';
import 'package:smartstock/data/repository/notification_repository.dart';
import 'package:smartstock/presentation/screens/expires_screen.dart';
import 'package:smartstock/presentation/screens/login.dart';
import 'package:smartstock/presentation/screens/splash_screen.dart';
import 'package:smartstock/util/background_task.dart';
import 'package:smartstock/util/notification_helper.dart';
import 'package:smartstock/util/theme/light_theme_mode.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:smartstock/domain/cubit/locale_cubit.dart';
import 'dart:convert';
import 'package:smartstock/presentation/screens/home.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';
import 'util/theme/dark_them_mode.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Notifications
  await NotificationHelper.initializeNotifications((payload) async {
    if (payload != null) {
      try {
        final data = jsonDecode(payload);
        final route = data['route'];
        if (route == 'alerts') {
          // You could pass the entityId to the HomeScreen if it supports arguments, 
          // or push directly to the AlertsTab if it's standalone, but for now 
          // we can just push to HomeScreen which has AlertsTab inside it, 
          // or ideally change the HomeScreen index.
          // For now, let's push a new HomeScreen since it contains the alerts.
          navigatorKey.currentState?.pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
            (Route<dynamic> r) => false,
          );
        }
      } catch (e) {
        // Fallback or handle parse error
        if (payload == 'expiring_clients') {
          navigatorKey.currentState?.push(MaterialPageRoute(
            builder: (_) => const ExpiringClientsScreen(),
          ));
        }
      }
    }
  });

  // Background Task Initialization
  BackgroundTask.initializeWorkManager();
  BackgroundTask.registerPeriodicTask();

  runApp(const MyApp());
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ClientCubit>(
          create: (_) => ClientCubit(Repository())..getAllClients(),
        ),
        BlocProvider<ProductCubit>(
          create: (_) => ProductCubit(Repository()),
        ),
        BlocProvider<LocaleCubit>(
          create: (_) => LocaleCubit()..getSavedLanguage(),
        ),
        BlocProvider<ThemeCubit>(
          create: (_) => ThemeCubit()..getSavedTheme(),
        ),
        BlocProvider<AuthCubit>(
          create: (_) => AuthCubit()..checkAuthStatus(),
        ),
        BlocProvider<NotificationCubit>(
          create: (_) => NotificationCubit(NotificationRepository())..loadNotifications(),
        ),
      ],
      child: BlocBuilder<LocaleCubit, LocaleState>(
        builder: (context, localeState) {
          return BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, themeState) {
              return MaterialApp(
                navigatorKey: navigatorKey,
                debugShowCheckedModeBanner: false,
                title: 'smartstock',
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                supportedLocales: const [
                  Locale('en', ''),
                  Locale('ar', ''),
                ],
                locale: localeState.locale,
                theme: AppLightTheme.theme,
                darkTheme: AppDarkTheme.theme,
                themeMode: themeState.themeMode,
                initialRoute: '/',
                routes: {
                  '/': (context) => const SplashScreen(),
                  '/login': (context) => const LoginScreen(),
                },
              );
            },
          );
        },
      ),
    );
  }
}
