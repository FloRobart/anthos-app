import 'package:anthos_app/domain/models/tracks/weight_level.dart';
import 'package:anthos_app/domain/shuffle/capped_probabilities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  double sumOf(List<double> values) =>
      values.fold(0, (sum, value) => sum + value);

  group('computeCappedProbabilities', () {
    test('shares the chances in proportion to the weights when no track reaches the cap', () {
      final probabilities = computeCappedProbabilities([1, 1, 2, 4, 2], 0.5);

      expect(
        probabilities,
        [0.1, 0.1, 0.2, 0.4, 0.2].map((value) => closeTo(value, 1e-9)),
      );
    });

    test('caps a heavy track and shares the rest between the others', () {
      final weights = [
        WeightLevel.weightOf(WeightLevel.maximum),
        ...List.filled(9, WeightLevel.weightOf(0)),
      ];

      final probabilities = computeCappedProbabilities(weights, 0.30);

      expect(probabilities.first, closeTo(0.30, 1e-9));
      expect(probabilities.skip(1), everyElement(closeTo(0.70 / 9, 1e-9)));
      expect(sumOf(probabilities), closeTo(1, 1e-9));
    });

    test(
      'caps every track that would go over the cap once the others are capped',
      () {
        final probabilities = computeCappedProbabilities([
          1000,
          900,
          1,
          1,
          1,
          1,
          1,
          1,
          1,
          1,
        ], 0.30);

        expect(probabilities[0], closeTo(0.30, 1e-9));
        expect(probabilities[1], closeTo(0.30, 1e-9));
        expect(probabilities.skip(2), everyElement(closeTo(0.40 / 8, 1e-9)));
      },
    );

    test('never goes below an equal share: 2 tracks can always reach 50 %', () {
      final probabilities = computeCappedProbabilities([1000, 1], 0.30);

      expect(probabilities[0], closeTo(0.5, 1e-9));
      expect(probabilities[1], closeTo(0.5, 1e-9));
    });

    test(
      'gives no track 0 %, even at the lowest frequency against the highest',
      () {
        final weights = [
          WeightLevel.weightOf(WeightLevel.minimum),
          ...List.filled(50, WeightLevel.weightOf(WeightLevel.maximum)),
        ];

        final probabilities = computeCappedProbabilities(weights, 0.30);

        expect(probabilities.first, greaterThan(0));
        expect(sumOf(probabilities), closeTo(1, 1e-9));
      },
    );

    test('returns nothing for no track, and everything for a single one', () {
      expect(computeCappedProbabilities([], 0.30), isEmpty);
      expect(computeCappedProbabilities([3], 0.30), [1.0]);
    });
  });
}
