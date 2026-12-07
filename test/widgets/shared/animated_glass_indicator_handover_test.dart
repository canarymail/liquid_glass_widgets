// AnimatedGlassIndicator's hand-over between the resting pill and the glass:
// as one fades out the other fades in by the same amount, so the indicator
// never thins out on its way into or out of a move.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:liquid_glass_widgets/widgets/shared/glass_effect.dart';

import '../../shared/test_helpers.dart';

Widget _indicator(double thickness, GlassQuality quality) => createTestApp(
      child: SizedBox(
        width: 400,
        height: 80,
        child: Stack(
          children: [
            AnimatedGlassIndicator(
              velocity: 0,
              itemCount: 2,
              alignment: Alignment.centerLeft,
              thickness: thickness,
              quality: quality,
              indicatorColor: Colors.white,
              isBackgroundIndicator: false,
            ),
          ],
        ),
      ),
    );

/// How much of the resting pill shows.
double _pill(WidgetTester tester) {
  final opacities = find.descendant(
    of: find.byType(AnimatedGlassIndicator),
    matching: find.byType(Opacity),
  );
  return opacities.evaluate().isEmpty
      ? 0
      : tester.widget<Opacity>(opacities.first).opacity;
}

/// How much of the glass shows.
double _glass(WidgetTester tester) {
  final effects = find.byType(GlassEffect);
  return effects.evaluate().isEmpty
      ? 0
      : tester.widget<GlassEffect>(effects.first).settings.visibility;
}

void main() {
  for (final inputQuality in [GlassQuality.premium, GlassQuality.standard]) {
    testWidgets(
        '${inputQuality.name}: the pill and the glass add up to a whole '
        'indicator at every point of the spring', (tester) async {
      // Arrange: the spring's way up after a tap, and down as it settles.
      // The glass used to reach full visibility only at 1.0 while the pill
      // was gone at 0.15, so at 0.3 a third of an indicator showed.
      const inputThicknesses = [0.02, 0.05, 0.1, 0.15, 0.3, 0.6, 1.0];

      for (final inputThickness in inputThicknesses) {
        // Act
        await tester.pumpWidget(_indicator(inputThickness, inputQuality));
        final actualPill = _pill(tester);
        final actualGlass = _glass(tester);

        // Assert
        expect(actualPill + actualGlass, closeTo(1.0, 0.001),
            reason: 'thickness $inputThickness: pill $actualPill, '
                'glass $actualGlass');
      }
    });
  }

  testWidgets('at rest only the pill shows, and in a move only the glass',
      (tester) async {
    // Act
    await tester.pumpWidget(_indicator(0, GlassQuality.premium));
    final actualRestPill = _pill(tester);
    final actualRestGlass = _glass(tester);
    await tester.pumpWidget(_indicator(0.5, GlassQuality.premium));
    final actualMovingPill = _pill(tester);
    final actualMovingGlass = _glass(tester);

    // Assert
    expect(actualRestPill, 1.0);
    expect(actualRestGlass, 0.0);
    expect(actualMovingPill, 0.0);
    expect(actualMovingGlass, 1.0);
  });
}
