import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:warsha_app/core/theme/app_theme.dart';
import 'package:warsha_app/features/customer/presentation/screens/my_vehicles_screen.dart';
import 'package:warsha_app/features/vehicle/data/models/vehicle_model.dart';
import 'package:warsha_app/features/vehicle/data/repositories/vehicle_repository.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_list_cubit.dart';
import 'package:warsha_app/generated/app_localizations.dart';
import 'package:warsha_app/injection_container.dart';

class MockVehicleRepository extends Mock implements VehicleRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    if (sl.isRegistered<SharedPreferences>()) {
      await sl.unregister<SharedPreferences>();
    }
    sl.registerSingleton<SharedPreferences>(
      await SharedPreferences.getInstance(),
    );
  });

  tearDownAll(() => GetIt.instance.reset());

  // Regression coverage: short and horizontally paged views must still arm
  // the vertical RefreshIndicator.
  for (final vehicleCount in [0, 1, 2]) {
    testWidgets('pull-to-refresh reloads the $vehicleCount-vehicle view', (
      tester,
    ) async {
      final repository = MockVehicleRepository();
      final vehicles = List.generate(vehicleCount, _vehicle);
      when(
        () => repository.getVehicles(),
      ).thenAnswer((_) async => Right(vehicles));

      final cubit = VehicleListCubit(vehicleRepository: repository);
      addTearDown(cubit.close);
      await cubit.loadVehicles();

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: S.supportedLocales,
          localizationsDelegates: S.localizationsDelegates,
          theme: AppTheme.dark(locale: 'en'),
          home: BlocProvider.value(
            value: cubit,
            child: const MyVehiclesScreen(),
          ),
        ),
      );
      await tester.pump();

      final refreshHost = find.byType(CustomScrollView);
      expect(refreshHost, findsOneWidget);

      final dragTarget = vehicleCount > 1 ? find.byType(PageView) : refreshHost;
      await tester.drag(dragTarget, const Offset(0, 300));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      verify(() => repository.getVehicles()).called(2);
    });
  }
}

VehicleModel _vehicle(int index) => VehicleModel(
  id: 'vehicle-$index',
  ownerId: 'owner-1',
  brandName: 'Toyota',
  modelName: 'Camry',
  year: 2024,
  mileage: 12000,
  createdAt: DateTime(2026, 1, 1),
);
