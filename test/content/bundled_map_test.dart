import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/features/journey/application/journey_providers.dart';
import 'package:hidden_world/features/journey/domain/journey.dart';
import 'package:hidden_world/features/journey/presentation/relief_map.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the shipped map draws and moves', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    late JourneyPlace city;
    late MapArt art;
    await tester.runAsync(() async {
      final journey = await container.read(journeyProvider.future);
      city = journey.places.firstWhere((place) => place.map != null);
      container.listen(mapArtProvider(city.map!), (_, _) {});
      art = await container.read(mapArtProvider(city.map!).future);
    });
    expect(art.program, isNotNull);
    // The sky is farther than the quay.
    expect(
      art.nearnessAt(const Offset(0.5, 0.05)),
      lessThan(art.nearnessAt(const Offset(0.5, 0.85))),
    );

    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(
          key: key,
          child: ReliefMap(
            art: art,
            spots: city.landmarks,
            states: [
              LandmarkState.done,
              LandmarkState.next,
              for (final _ in city.landmarks.skip(2)) LandmarkState.locked,
            ],
            mists: [
              for (final (i, landmark) in city.landmarks.indexed)
                if (i > 0) (middle: landmark.middle, clearing: i == 1),
            ],
            signs: const [],
            target: city.landmarks[1].middle,
          ),
        ),
      ),
    );

    Future<List<int>> shot() async {
      final bytes = await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 0.2);
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        image.dispose();
        return data!.buffer.asUint8List();
      });
      return bytes!;
    }

    final first = await shot();
    // A picture, not one flat colour.
    expect(first.toSet().length, greaterThan(100));
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(await shot(), isNot(first));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
