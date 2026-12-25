import 'dart:math';

import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:anthos_app/domain/shuffle/track_probability.dart';
import 'package:anthos_app/domain/shuffle/weighted_track_picker.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_library.dart';

void main() {
  const picker = WeightedTrackPicker();

  group('recentExclusionCount', () {
    test(
      'sets aside half of the other tracks, between 1 and 3, never all of them',
      () {
        expect(WeightedTrackPicker.recentExclusionCount(0), 0);
        expect(WeightedTrackPicker.recentExclusionCount(1), 0);
        expect(WeightedTrackPicker.recentExclusionCount(2), 1);
        expect(WeightedTrackPicker.recentExclusionCount(3), 1);
        expect(WeightedTrackPicker.recentExclusionCount(5), 2);
        expect(WeightedTrackPicker.recentExclusionCount(7), 3);
        expect(WeightedTrackPicker.recentExclusionCount(5000), 3);
      },
    );
  });

  group('pickNext', () {
    test('plays the only track again and again', () {
      final track = buildTestTrack('a');

      final pickedTrack = picker.pickNext(
        pool: [track],
        recentFingerprints: ['a'],
        random: Random(1),
      );

      expect(pickedTrack, track);
    });

    test('never draws one of the last tracks played', () {
      final pool = [
        for (final name in 'abcdefgh'.split('')) buildTestTrack(name),
      ];
      final random = Random(7);

      for (var draw = 0; draw < 500; draw++) {
        final pickedTrack = picker.pickNext(
          pool: pool,
          recentFingerprints: ['a', 'b', 'c'],
          random: random,
        );

        expect(['a', 'b', 'c'], isNot(contains(pickedTrack?.fingerprint)));
      }
    });

    test('draws the tracks as often as their frequency says', () {
      final pool = [
        buildTestTrack('often', weightLevel: 6),
        for (var index = 0; index < 9; index++) buildTestTrack('track$index'),
      ];
      final random = Random(42);
      const drawCount = 20000;
      var oftenCount = 0;

      for (var draw = 0; draw < drawCount; draw++) {
        final pickedTrack = picker.pickNext(
          pool: pool,
          recentFingerprints: [],
          random: random,
        );
        if (pickedTrack?.fingerprint == 'often') oftenCount++;
      }

      final expectedShare = computeTrackProbability(pool.first, pool)!;
      expect(oftenCount / drawCount, closeTo(expectedShare, 0.015));
    });

    test('returns null for an empty pool', () {
      expect(
        picker.pickNext(
          pool: <Track>[],
          recentFingerprints: [],
          random: Random(),
        ),
        isNull,
      );
    });
  });
}
