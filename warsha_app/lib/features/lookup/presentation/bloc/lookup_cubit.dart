import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/features/lookup/data/repositories/lookup_repository_impl.dart';

// ── States ──

class LookupState extends Equatable {
  final List<LookupModel> brands;
  final List<LookupModel> fuelTypes;
  final List<LookupModel> transmissionTypes;
  final List<LookupModel> colors;
  final List<LookupModel> serviceCategories;
  final List<ServiceModel> services;
  final bool isLoading;
  final String? error;

  const LookupState({
    this.brands = const [],
    this.fuelTypes = const [],
    this.transmissionTypes = const [],
    this.colors = const [],
    this.serviceCategories = const [],
    this.services = const [],
    this.isLoading = false,
    this.error,
  });

  LookupState copyWith({
    List<LookupModel>? brands,
    List<LookupModel>? fuelTypes,
    List<LookupModel>? transmissionTypes,
    List<LookupModel>? colors,
    List<LookupModel>? serviceCategories,
    List<ServiceModel>? services,
    bool? isLoading,
    String? error,
  }) {
    return LookupState(
      brands: brands ?? this.brands,
      fuelTypes: fuelTypes ?? this.fuelTypes,
      transmissionTypes: transmissionTypes ?? this.transmissionTypes,
      colors: colors ?? this.colors,
      serviceCategories: serviceCategories ?? this.serviceCategories,
      services: services ?? this.services,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  @override
  List<Object?> get props => [
        brands,
        fuelTypes,
        transmissionTypes,
        colors,
        serviceCategories,
        services,
        isLoading,
        error,
      ];
}

// ── Cubit ──

class LookupCubit extends Cubit<LookupState> {
  final LookupRepository _lookupRepository;

  LookupCubit({required LookupRepository lookupRepository})
      : _lookupRepository = lookupRepository,
        super(const LookupState());

  bool _loaded = false;

  Future<void> loadAll({bool force = false}) async {
    if (_loaded && !force) return;
    emit(state.copyWith(isLoading: true));

    final results = await Future.wait([
      _lookupRepository.getBrands(),
      _lookupRepository.getFuelTypes(),
      _lookupRepository.getTransmissionTypes(),
      _lookupRepository.getColors(),
      _lookupRepository.getServiceCategories(),
      _lookupRepository.getServices(),
    ]);

    final brands = results[0].fold((_) => <LookupModel>[], (v) => v as List<LookupModel>);
    final fuelTypes = results[1].fold((_) => <LookupModel>[], (v) => v as List<LookupModel>);
    final transmissionTypes = results[2].fold((_) => <LookupModel>[], (v) => v as List<LookupModel>);
    final colors = results[3].fold((_) => <LookupModel>[], (v) => v as List<LookupModel>);
    final serviceCategories = results[4].fold((_) => <LookupModel>[], (v) => v as List<LookupModel>);
    final services = results[5].fold((_) => <ServiceModel>[], (v) => v as List<ServiceModel>);

    _loaded = true;
    emit(state.copyWith(
      brands: brands,
      fuelTypes: fuelTypes,
      transmissionTypes: transmissionTypes,
      colors: colors,
      serviceCategories: serviceCategories,
      services: services,
      isLoading: false,
    ));
  }

  Future<List<VehicleModelLookup>> getModels(String brandId) async {
    final result = await _lookupRepository.getModels(brandId);
    return result.fold((_) => [], (models) => models);
  }
}
