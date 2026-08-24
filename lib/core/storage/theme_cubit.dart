import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'hive_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
enum ThemePreference { light, dark, system }

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._repository)
    : preference = _readPreference(),
      super(_modeFor(_readPreference()));

  final HiveProfileRepository _repository;
  ThemePreference preference;

  static ThemePreference _readPreference() {
    final value = Hive.box<dynamic>(HiveBoxes.settings).get('theme');
    return ThemePreference.values.firstWhere(
      (item) => item.name == value,
      orElse: () => HiveProfileRepository().readDarkMode()
          ? ThemePreference.dark
          : ThemePreference.light,
    );
  }

  static ThemeMode _modeFor(ThemePreference value) => switch (value) {
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
    ThemePreference.system => ThemeMode.system,
  };

  Future<void> setDarkMode(bool enabled) async {
    await setPreference(enabled ? ThemePreference.dark : ThemePreference.light);
  }

  Future<void> setPreference(ThemePreference value) async {
    preference = value;
    await Hive.box<dynamic>(HiveBoxes.settings).put('theme', value.name);
    await _repository.saveDarkMode(value == ThemePreference.dark);
    emit(_modeFor(value));
  }
}
