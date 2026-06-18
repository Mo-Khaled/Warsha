import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warsha_app/core/network/dio_client.dart';
import 'package:warsha_app/core/storage/secure_storage.dart';
import 'package:warsha_app/features/auth/presentation/bloc/auth_bloc.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // External
  final sharedPrefs = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPrefs);

  // Core
  sl.registerLazySingleton(() => SecureStorage());
  sl.registerLazySingleton(() => DioClient(secureStorage: sl()));

  // Auth (stub — will be expanded in Phase 2)
  sl.registerFactory(() => AuthBloc());
}
