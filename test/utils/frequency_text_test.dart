import 'package:anthos_app/utils/frequency_text.dart';
import 'package:flutter_test/flutter_test.dart';

/* French typography puts a narrow no-break space before "%" */
const String _space = '\u202F';

void main() {
  test('writes the level of frequency with its sign', () {
    expect(formatWeightLevel(3), '+3');
    expect(formatWeightLevel(-2), '−2');
    expect(formatWeightLevel(0), '0');
  });

  test('writes how much more often a track comes', () {
    expect(formatWeightMultiplier(0), '×1,00');
    expect(formatWeightMultiplier(3), '×1,95');
    expect(formatWeightMultiplier(20), '×87');
  });

  test('writes the probabilities in French', () {
    expect(formatProbability(0.042), '4,2$_space%');
    expect(formatProbability(0.3), '30$_space%');
    expect(formatProbability(0.0004), '<${_space}0,1$_space%');
    expect(describeFrequency(3, 0.042), 'Fréquence +3 · 4,2$_space%');
    expect(describeFrequency(-1, null), 'Fréquence −1');
  });

  test('says when a press has reached a bound of the frequency', () {
    expect(describeNewFrequency(4, 0.051), 'Fréquence +4 · 5,1$_space%');
    expect(describeNewFrequency(20, 0.3), 'Fréquence +20 · maximum');
    expect(describeNewFrequency(-10, 0.001), 'Fréquence −10 · minimum');
  });
}
