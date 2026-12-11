import 'package:flutter/material.dart';

sealed class ThemeState {
  const ThemeState();

  ThemeMode get mode;
}

final class ThemeInitial extends ThemeState {
  const ThemeInitial();

  @override
  ThemeMode get mode => ThemeMode.system;
}

final class ThemeChanged extends ThemeState {
  const ThemeChanged(this.mode);

  @override
  final ThemeMode mode;
}
