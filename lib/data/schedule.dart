import 'dart:math';

enum Rating { forgot, hard, good, easy }

const stepDays = [0, 1, 3, 7, 14, 21, 30];

int nextStep(int step, Rating rating) => switch (rating) {
      Rating.forgot => 1,
      Rating.hard => step,
      Rating.good => min(step + 1, 6),
      Rating.easy => min(step + 2, 6),
    };

/// Days until the word comes back; never the same day.
int gapDays(int step, Rating rating) => max(1, stepDays[nextStep(step, rating)]);

String isoDay(DateTime d) => d.toIso8601String().split('T').first;
