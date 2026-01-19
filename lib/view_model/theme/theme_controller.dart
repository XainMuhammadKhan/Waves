import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ThemeController extends GetxController {
  static const _storageKey = 'isDarkTheme';
  final GetStorage _box = GetStorage();

  final isDark = false.obs;

  ThemeMode get mode => isDark.value ? ThemeMode.dark : ThemeMode.light;

  @override
  void onInit() {
    super.onInit();
    final stored = _box.read(_storageKey);
    if (stored != null && stored is bool) {
      isDark.value = stored;
    }
  }

  void toggle() {
    isDark.value = !isDark.value;
    _box.write(_storageKey, isDark.value);
  }
}
