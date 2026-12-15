import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/app/design_scale.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<({Size canvas, double ratio})> pumpOn(
    WidgetTester tester,
    Size screen, {
    VoidCallback? onTap,
  }) async {
    tester.view.physicalSize = screen * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    late Size canvas;
    late double ratio;
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => DesignScale(child: child!),
        home: Builder(
          builder: (context) {
            canvas = MediaQuery.sizeOf(context);
            ratio = MediaQuery.devicePixelRatioOf(context);
            return Align(
              alignment: Alignment.bottomRight,
              child: ElevatedButton(
                onPressed: onTap,
                child: const Text('Köşe'),
              ),
            );
          },
        ),
      ),
    );
    return (canvas: canvas, ratio: ratio);
  }

  test('the canvas scale follows the tighter side', () {
    expect(DesignScale.scaleFor(const Size(392, 850)), 1);
    expect(DesignScale.scaleFor(const Size(327, 582)), closeTo(0.685, 1e-3));
    expect(DesignScale.scaleFor(const Size(800, 1280)), closeTo(1.506, 1e-3));
  });

  testWidgets('a small phone gets the full design height, scaled down', (
    tester,
  ) async {
    var taps = 0;
    final seen = await pumpOn(
      tester,
      const Size(327, 582),
      onTap: () => taps++,
    );
    expect(seen.canvas.height, closeTo(850, 0.5));
    expect(seen.canvas.width, greaterThanOrEqualTo(392));
    expect(seen.ratio, closeTo(2 * 582 / 850, 1e-3));
    // The corner button is still on the screen and takes taps.
    final rect = tester.getRect(find.text('Köşe'));
    expect(rect.right, lessThanOrEqualTo(327));
    expect(rect.bottom, lessThanOrEqualTo(582));
    await tester.tap(find.text('Köşe'));
    expect(taps, 1);
  });

  testWidgets('a tablet gets a larger view of a phone-sized canvas', (
    tester,
  ) async {
    final seen = await pumpOn(tester, const Size(800, 1280));
    expect(seen.canvas.height, closeTo(850, 0.5));
    expect(seen.canvas.width, closeTo(800 / 1.506, 1));
  });

  testWidgets('the phone it was made on is left as it is', (tester) async {
    final seen = await pumpOn(tester, const Size(392, 850));
    expect(seen.canvas, const Size(392, 850));
  });
}
