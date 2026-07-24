import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/features/vehicle/data/models/vehicle_model.dart';
import 'package:warsha_app/features/vehicle/data/repositories/vehicle_repository.dart';
import 'package:warsha_app/features/vehicle/presentation/bloc/vehicle_list_cubit.dart';

class MockVehicleRepository extends Mock implements VehicleRepository {}

final _vehicle = VehicleModel(
  id: 'vehicle-1',
  ownerId: 'owner-1',
  brandName: 'Toyota',
  modelName: 'Camry',
  year: 2024,
  mileage: 12000,
  createdAt: DateTime(2026, 1, 1),
);

void main() {
  late MockVehicleRepository repository;

  setUp(() {
    repository = MockVehicleRepository();
  });

  VehicleListCubit buildCubit() =>
      VehicleListCubit(vehicleRepository: repository);

  group('VehicleListCubit', () {
    blocTest<VehicleListCubit, VehicleListState>(
      'emits loading and loaded states on a successful reload',
      build: buildCubit,
      setUp: () {
        when(
          () => repository.getVehicles(),
        ).thenAnswer((_) async => Right([_vehicle]));
      },
      act: (cubit) async {
        await cubit.loadVehicles();
        await cubit.loadVehicles();
      },
      expect: () => [
        isA<VehicleListLoading>(),
        isA<VehicleListLoaded>().having((state) => state.vehicles, 'vehicles', [
          _vehicle,
        ]),
        isA<VehicleListLoading>(),
        isA<VehicleListLoaded>().having((state) => state.vehicles, 'vehicles', [
          _vehicle,
        ]),
      ],
      verify: (_) => verify(() => repository.getVehicles()).called(2),
    );

    blocTest<VehicleListCubit, VehicleListState>(
      'emits loading and error states when a reload fails',
      build: buildCubit,
      setUp: () {
        when(() => repository.getVehicles()).thenAnswer(
          (_) async => const Left(ServerFailure('Unable to load vehicles')),
        );
      },
      act: (cubit) => cubit.loadVehicles(),
      expect: () => [
        isA<VehicleListLoading>(),
        isA<VehicleListError>().having(
          (state) => state.message,
          'message',
          'Unable to load vehicles',
        ),
      ],
      verify: (_) => verify(() => repository.getVehicles()).called(1),
    );
  });
}
