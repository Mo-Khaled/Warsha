import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/core/constants/app_constants.dart';
import 'package:warsha_app/core/realtime/lookup_realtime_sync_service.dart';
import 'package:warsha_app/core/router/app_router.dart';
import 'package:warsha_app/core/theme/app_theme.dart';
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

  @override
  void initState() {
    super.initState();
    _authBloc = sl<AuthBloc>();
    _lookupCubit = sl<LookupCubit>();
    _lookupRealtimeSyncService = sl<LookupRealtimeSyncService>();
    _appRouter = AppRouter(authBloc: _authBloc);
    _loadLocale();
    _authBloc.add(AuthCheckRequested());
    unawaited(_lookupRealtimeSyncService.start());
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

  @override
  Widget build(BuildContext context) {
    return WarshaLocaleScope(
      setLocale: setLocale,
      child: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: _authBloc),
          BlocProvider.value(value: _lookupCubit),
        ],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Warsha',
          theme: AppTheme.dark(locale: _locale.languageCode),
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
              child: child!,
            );
          },
        ),
      ),
    );
  }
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
