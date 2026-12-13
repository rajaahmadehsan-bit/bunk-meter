import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Status filter on the Courses screen.
enum CourseFilter { all, safe, atRisk, over }

/// User preferences saved with SharedPreferences and loaded on startup.
/// Each setting is a ValueNotifier so the UI rebuilds when it changes.
class SettingsService {
  SettingsService._();

  static const _kDarkMode = 'dark_mode';
  static const _kFilter = 'course_filter';
  static const _kCountry = 'holiday_country';

  static SharedPreferences? _prefs;

  static final darkMode = ValueNotifier<bool>(false);
  static final courseFilter = ValueNotifier<CourseFilter>(CourseFilter.all);

  /// Country code for the holidays screen, or null if never chosen.
  static final holidayCountry = ValueNotifier<String?>(null);

  /// Called once in main() before runApp.
  static Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _prefs = p;
    darkMode.value = p.getBool(_kDarkMode) ?? false;
    courseFilter.value = CourseFilter.values.firstWhere(
      (f) => f.name == p.getString(_kFilter),
      orElse: () => CourseFilter.all,
    );
    holidayCountry.value = p.getString(_kCountry);
  }

  static Future<void> setDarkMode(bool value) async {
    darkMode.value = value;
    await _prefs?.setBool(_kDarkMode, value);
  }

  static Future<void> setCourseFilter(CourseFilter value) async {
    courseFilter.value = value;
    await _prefs?.setString(_kFilter, value.name);
  }

  static Future<void> setHolidayCountry(String code) async {
    holidayCountry.value = code;
    await _prefs?.setString(_kCountry, code);
  }
}
