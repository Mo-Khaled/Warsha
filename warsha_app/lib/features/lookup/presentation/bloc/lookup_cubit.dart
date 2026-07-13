import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/core/realtime/lookup_changed_event.dart';
import 'package:warsha_app/features/lookup/data/repositories/lookup_repository_impl.dart';

// â”€â”€ States â”€â”€

class LookupState extends Equatable {
  final List<LookupModel> brands;
  final List<LookupModel> transmissionTypes;
  final List<LookupModel> colors;
  final List<LookupModel> serviceCategories;
  final List<ServiceModel> services;
  final Map<String, List<VehicleModelLookup>> modelsByBrand;
  final bool isLoading;
  final String? error;

  const LookupState({
    this.brands = const [],
    this.transmissionTypes = const [],
    this.colors = const [],
    this.serviceCategories = const [],
    this.services = const [],
    this.modelsByBrand = const {},
    this.isLoading = false,
    this.error,
  });

  LookupState copyWith({
    List<LookupModel>? brands,
    List<LookupModel>? transmissionTypes,
    List<LookupModel>? colors,
    List<LookupModel>? serviceCategories,
    List<ServiceModel>? services,
    Map<String, List<VehicleModelLookup>>? modelsByBrand,
    bool? isLoading,
    String? error,
  }) {
    return LookupState(
      brands: brands ?? this.brands,
      transmissionTypes: transmissionTypes ?? this.transmissionTypes,
      colors: colors ?? this.colors,
      serviceCategories: serviceCategories ?? this.serviceCategories,
      services: services ?? this.services,
      modelsByBrand: modelsByBrand ?? this.modelsByBrand,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  List<VehicleModelLookup> modelsFor(String brandId) =>
      modelsByBrand[brandId] ?? const [];

  @override
  List<Object?> get props => [
    brands,
    transmissionTypes,
    colors,
    serviceCategories,
    services,
    modelsByBrand,
    isLoading,
    error,
  ];
}

// â”€â”€ Cubit â”€â”€

class LookupCubit extends Cubit<LookupState> {
  static const _maxAge = Duration(seconds: 60);

  final LookupRepository _lookupRepository;

  LookupCubit({required LookupRepository lookupRepository})
    : _lookupRepository = lookupRepository,
      super(const LookupState());

  bool _loaded = false;
  DateTime? _lastLoadedAt;
  final Map<String, DateTime> _modelsLoadedAt = {};

  Future<void> loadAll({bool force = false}) async {
    final stale =
        _lastLoadedAt == null ||
        DateTime.now().difference(_lastLoadedAt!) > _maxAge;
    if (_loaded && !force && !stale) return;
    emit(state.copyWith(isLoading: true));

    final results = await Future.wait([
      _lookupRepository.getBrands(),
      _lookupRepository.getTransmissionTypes(),
      _lookupRepository.getColors(),
      _lookupRepository.getServiceCategories(),
      _lookupRepository.getServices(),
    ]);

    final brands = results[0].fold(
      (_) => <LookupModel>[],
      (v) => v as List<LookupModel>,
    );
    final transmissionTypes = results[1].fold(
      (_) => <LookupModel>[],
      (v) => v as List<LookupModel>,
    );
    final colors = results[2].fold(
      (_) => <LookupModel>[],
      (v) => v as List<LookupModel>,
    );
    final serviceCategories = results[3].fold(
      (_) => <LookupModel>[],
      (v) => v as List<LookupModel>,
    );
    final services = results[4].fold(
      (_) => <ServiceModel>[],
      (v) => v as List<ServiceModel>,
    );

    _loaded = true;
    _lastLoadedAt = DateTime.now();
    emit(
      state.copyWith(
        brands: brands,
        transmissionTypes: transmissionTypes,
        colors: colors,
        serviceCategories: serviceCategories,
        services: services,
        isLoading: false,
      ),
    );
  }

  Future<List<VehicleModelLookup>> getModels(
    String brandId, {
    bool force = false,
  }) async {
    final loadedAt = _modelsLoadedAt[brandId];
    final stale = loadedAt == null || DateTime.now().difference(loadedAt) > _maxAge;
    if (!force && !stale && state.modelsByBrand.containsKey(brandId)) {
      return state.modelsFor(brandId);
    }

    final result = await _lookupRepository.getModels(brandId);
    final models = result.fold(
      (_) => <VehicleModelLookup>[],
      (models) => models,
    );

    _modelsLoadedAt[brandId] = DateTime.now();
    emit(
      state.copyWith(modelsByBrand: {...state.modelsByBrand, brandId: models}),
    );

    return models;
  }

  Future<void> applyRealtimeChange(LookupChangedEvent event) async {
    if (event.type == 'models' && event.parentId != null) {
      if (state.modelsByBrand.containsKey(event.parentId)) {
        await getModels(event.parentId!, force: true);
      }
      return;
    }

    await loadAll(force: true);
  }
}
