enum GoldKarat {
  k24,
  k21,
  k18;

  // Value
  int get value => switch (this) {
    GoldKarat.k24 => 24,
    GoldKarat.k21 => 21,
    GoldKarat.k18 => 18,
  };

  // Factor
  double get factor => value / 24;
}
