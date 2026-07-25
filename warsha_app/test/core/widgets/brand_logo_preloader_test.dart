import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/core/widgets/brand_logo_preloader.dart';
import 'package:warsha_app/features/lookup/presentation/bloc/lookup_cubit.dart';

class _MockLookupCubit extends Mock implements LookupCubit {}

void main() {
  late _MockLookupCubit lookupCubit;
  late StreamController<LookupState> stateController;
  late LookupState currentState;

  setUp(() {
    lookupCubit = _MockLookupCubit();
    stateController = StreamController<LookupState>.broadcast();
    currentState = const LookupState();
    when(() => lookupCubit.state).thenAnswer((_) => currentState);
    when(() => lookupCubit.stream).thenAnswer((_) => stateController.stream);
  });

  tearDown(() => stateController.close());

  Future<void> pumpPreloader(
    WidgetTester tester, {
    required Iterable<String?> brandIds,
    required List<String> preloadedUrls,
  }) => tester.pumpWidget(
    MaterialApp(
      home: BlocProvider<LookupCubit>.value(
        value: lookupCubit,
        child: BrandLogoPreloader(
          brandIds: brandIds,
          preloadImage: preloadedUrls.add,
        ),
      ),
    ),
  );

  testWidgets('preloads each owned brand URL once', (tester) async {
    currentState = const LookupState(
      brands: [
        LookupModel(
          id: 'byd',
          name: 'BYD',
          logoUrl: 'https://example.com/byd.png',
        ),
        LookupModel(
          id: 'bmw',
          name: 'BMW',
          logoUrl: 'https://example.com/bmw.png',
        ),
      ],
    );
    final preloadedUrls = <String>[];

    await pumpPreloader(
      tester,
      brandIds: const ['byd', 'bmw', 'byd', 'missing', null],
      preloadedUrls: preloadedUrls,
    );
    await tester.pump();

    expect(preloadedUrls, [
      'https://example.com/byd.png',
      'https://example.com/bmw.png',
    ]);
  });

  testWidgets('does nothing for missing logo URLs or unknown brands', (
    tester,
  ) async {
    currentState = const LookupState(
      brands: [LookupModel(id: 'byd', name: 'BYD')],
    );
    final preloadedUrls = <String>[];

    await pumpPreloader(
      tester,
      brandIds: const ['byd', 'missing', null],
      preloadedUrls: preloadedUrls,
    );
    await tester.pump();

    expect(preloadedUrls, isEmpty);
  });

  testWidgets('preloads once the lookup catalogue arrives after vehicles', (
    tester,
  ) async {
    final preloadedUrls = <String>[];
    await pumpPreloader(
      tester,
      brandIds: const ['byd'],
      preloadedUrls: preloadedUrls,
    );
    await tester.pump();
    expect(preloadedUrls, isEmpty);

    currentState = const LookupState(
      brands: [
        LookupModel(
          id: 'byd',
          name: 'BYD',
          logoUrl: 'https://example.com/byd.png',
        ),
      ],
    );
    stateController.add(currentState);
    await tester.pump();

    expect(preloadedUrls, ['https://example.com/byd.png']);
  });
}
