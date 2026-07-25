import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/core/constants/api_constants.dart';
import 'package:warsha_app/core/constants/app_constants.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/core/realtime/lookup_realtime_sync_service.dart';
import 'package:warsha_app/core/router/app_router.dart';
import 'package:warsha_app/core/services/push_notification_service.dart';
import 'package:warsha_app/core/theme/app_theme.dart';
import 'package:warsha_app/core/theme/theme_mode_preference.dart';
import 'package:warsha_app/core/widgets/maintenance_screen.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:warsha_app/features/lookup/presentation/bloc/lookup_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warsha_app/injection_container.dart';

class WarshaApp extends StatefulWidget {
  const WarshaApp({super.key});

  @override
  State<WarshaApp> createState() => _WarshaAppState();
}

class _WarshaAppState extends State<WarshaApp> {
  late final AuthBloc _authBloc;
  late final LookupCubit _lookupCubit;
  late final LookupRealtimeSyncService _lookupRealtimeSyncService;
  late final AppRouter _appRouter;
  Locale _locale = const Locale('ar');
  ThemeMode _themeMode = ThemeMode.system;

  bool _isPlatformActive = true;
  String? _maintenanceMessage;

  @override
  void initState() {
    super.initState();
    timeago.setLocaleMessages('ar', timeago.ArMessages());
    _authBloc = sl<AuthBloc>();
    _lookupCubit = sl<LookupCubit>();
    _lookupRealtimeSyncService = sl<LookupRealtimeSyncService>();
    _appRouter = AppRouter(authBloc: _authBloc);
    _loadLocale();
    _loadThemeMode();
    _authBloc.add(AuthCheckRequested());
    // Brand logos are resolved from the shared lookup catalogue. Load it once
    // at startup so dashboard and vehicle cards receive their logo URLs
    // without waiting for the user to visit a lookup-dependent form.
    unawaited(_lookupCubit.loadAll());
    unawaited(_lookupRealtimeSyncService.start());
    unawaited(_checkPlatformStatus());
    unawaited(PushNotificationService.instance.initialize(_appRouter.router));
  }

  Future<void> _checkPlatformStatus() async {
    try {
      final response = await sl<DioClient>().dio.get(ApiConstants.config);
      final data = response.data as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        _isPlatformActive = data['isPlatformActive'] as bool? ?? true;
        _maintenanceMessage = data['maintenanceMessage'] as String?;
      });
    } catch (_) {
      // Fail open: if the config check itself can't be reached, don't lock
      // users out of the app over a transient network issue.
    }
  }

  @override
  void dispose() {
    unawaited(_lookupRealtimeSyncService.stop());
    super.dispose();
  }

  Future<void> _loadLocale() async {
    final prefs = sl<SharedPreferences>();
    final code = prefs.getString(AppConstants.localeKey) ?? 'ar';
    setState(() => _locale = Locale(code));
  }

  void setLocale(Locale locale) {
    setState(() => _locale = locale);
  }

  Future<void> _loadThemeMode() async {
    final prefs = sl<SharedPreferences>();
    final storedMode = prefs.getString(AppConstants.themeModeKey);
    if (!mounted) return;
    setState(() => _themeMode = ThemeModePreference.fromStorage(storedMode));
  }

  Future<void> setThemeMode(ThemeMode themeMode) async {
    setState(() => _themeMode = themeMode);
    await sl<SharedPreferences>().setString(
      AppConstants.themeModeKey,
      ThemeModePreference.toStorage(themeMode),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WarshaThemeScope(
      themeMode: _themeMode,
      setThemeMode: setThemeMode,
      child: WarshaLocaleScope(
        setLocale: setLocale,
        child: MultiBlocProvider(
          providers: [
            BlocProvider.value(value: _authBloc),
            BlocProvider.value(value: _lookupCubit),
          ],
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'Warsha',
            theme: AppTheme.light(locale: _locale.languageCode),
            darkTheme: AppTheme.dark(locale: _locale.languageCode),
            themeMode: _themeMode,
            locale: _locale,
            supportedLocales: S.supportedLocales,
            localizationsDelegates: S.localizationsDelegates,
            routerConfig: _appRouter.router,
            builder: (context, child) {
              final mq = MediaQuery.of(context);
              return MediaQuery(
                data: mq.copyWith(
                  textScaler: mq.textScaler.clamp(
                    minScaleFactor: 1.0,
                    maxScaleFactor: 1.3,
                  ),
                ),
                child: _isPlatformActive
                    ? child!
                    : MaintenanceScreen(
                        message: _maintenanceMessage,
                        onRetry: () => unawaited(_checkPlatformStatus()),
                      ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class WarshaThemeScope extends InheritedWidget {
  const WarshaThemeScope({
    super.key,
    required this.themeMode,
    required this.setThemeMode,
    required super.child,
  });

  final ThemeMode themeMode;
  final Future<void> Function(ThemeMode themeMode) setThemeMode;

  static WarshaThemeScope of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<WarshaThemeScope>();
    assert(scope != null, 'WarshaThemeScope not found');
    return scope!;
  }

  @override
  bool updateShouldNotify(WarshaThemeScope oldWidget) =>
      themeMode != oldWidget.themeMode ||
      setThemeMode != oldWidget.setThemeMode;
}

class WarshaLocaleScope extends InheritedWidget {
  final void Function(Locale locale) setLocale;

  const WarshaLocaleScope({
    super.key,
    required this.setLocale,
    required super.child,
  });

  static WarshaLocaleScope of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<WarshaLocaleScope>();
    assert(scope != null, 'WarshaLocaleScope not found');
    return scope!;
  }

  @override
  bool updateShouldNotify(WarshaLocaleScope oldWidget) =>
      setLocale != oldWidget.setLocale;
}
