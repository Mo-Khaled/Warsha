import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:warsha_app/core/models/lookup_model.dart';
import 'package:warsha_app/core/theme/app_theme.dart';
import 'package:warsha_app/core/widgets/brand_logo.dart';
import 'package:warsha_app/core/widgets/monogram_avatar.dart';
import 'package:warsha_app/features/lookup/presentation/bloc/lookup_cubit.dart';

class _MockLookupCubit extends Mock implements LookupCubit {}

void main() {
  late _MockLookupCubit lookupCubit;

  setUp(() {
    lookupCubit = _MockLookupCubit();
    when(() => lookupCubit.stream).thenAnswer((_) => const Stream.empty());
  });

  Future<void> pumpLogo(
    WidgetTester tester, {
    required List<LookupModel> brands,
    required String brandName,
  }) async {
    when(() => lookupCubit.state).thenReturn(LookupState(brands: brands));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(locale: 'en'),
        home: BlocProvider<LookupCubit>.value(
          value: lookupCubit,
          child: Center(child: BrandLogo(brandName: brandName, size: 40)),
        ),
      ),
    );
  }

  testWidgets('uses contain inside the same square surface for wide logos', (
    tester,
  ) async {
    await pumpLogo(
      tester,
      brandName: 'BYD',
      brands: const [
        LookupModel(
          id: 'byd',
          name: 'BYD',
          logoUrl: 'https://example.com/byd.png',
        ),
      ],
    );

    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(image.fit, BoxFit.contain);
    expect(image.width, 40);
    expect(image.height, 40);
    expect(image.memCacheWidth, 96);
    expect(image.memCacheHeight, 96);
    expect(image.fadeInDuration, Duration.zero);
    expect(tester.getSize(find.byType(SizedBox).first), const Size(40, 40));
  });

  testWidgets('uses contain inside the same square surface for tall logos', (
    tester,
  ) async {
    await pumpLogo(
      tester,
      brandName: 'Tall Brand',
      brands: const [
        LookupModel(
          id: 'tall',
          name: 'Tall Brand',
          logoUrl: 'https://example.com/tall.png',
        ),
      ],
    );

    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage),
    );
    expect(image.fit, BoxFit.contain);
    expect(image.width, 40);
    expect(image.height, 40);
    expect(image.memCacheWidth, 96);
    expect(image.memCacheHeight, 96);
    expect(tester.getSize(find.byType(SizedBox).first), const Size(40, 40));
  });

  testWidgets('uses a monogram when the brand has no uploaded logo', (
    tester,
  ) async {
    await pumpLogo(
      tester,
      brandName: 'No Logo',
      brands: const [LookupModel(id: 'none', name: 'No Logo')],
    );

    expect(find.byType(MonogramAvatar), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNothing);
  });
}
