import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/generated/app_localizations.dart';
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
  late final AppRouter _appRouter;
  Locale _locale = const Locale('ar');

  @override
  void initState() {
    super.initState();
    _authBloc = sl<AuthBloc>();
    _lookupCubit = sl<LookupCubit>();
    _appRouter = AppRouter(authBloc: _authBloc);
    _loadLocale();
    _authBloc.add(AuthCheckRequested());
  }

  Future<void> _loadLocale() async {
    final prefs = sl<SharedPreferences>();
    final code = prefs.getString('locale') ?? 'ar';
    setState(() => _locale = Locale(code));
  }

  void setLocale(Locale locale) {
    setState(() => _locale = locale);
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _authBloc),
        BlocProvider.value(value: _lookupCubit),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is Authenticated) {
            _lookupCubit.loadAll();
          }
        },
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: 'Warsha',
          theme: AppTheme.light(locale: _locale.languageCode),
          locale: _locale,
          supportedLocales: S.supportedLocales,
          localizationsDelegates: S.localizationsDelegates,
          routerConfig: _appRouter.router,
        ),
      ),
    );
  }
}
