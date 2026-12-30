import 'package:flutter_test/flutter_test.dart';
import 'package:lexivault/data/schedule.dart';

void main() {
  test('ratings move a word along the schedule', () {
    expect(nextStep(0, Rating.good), 1);
    expect(nextStep(2, Rating.easy), 4);
    expect(nextStep(3, Rating.hard), 3);
    expect(nextStep(5, Rating.forgot), 1);
    expect(nextStep(6, Rating.easy), 6);
    expect(gapDays(0, Rating.hard), 1);
  });
}
