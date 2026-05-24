import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:stacked_services/stacked_services.dart';

final locator = GetIt.instance;

Future<void> setupLocator() async {
  // Register services
  locator.registerLazySingleton(() => NavigationService());
  locator.registerLazySingleton(() => DialogService());

  final snackbarService = SnackbarService();
  snackbarService.registerSnackbarConfig(
    SnackbarConfig(
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF0b436a),
      textColor: Colors.white,
      titleColor: Colors.white,
      messageColor: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      duration: const Duration(seconds: 3),
      isDismissible: true,
    ),
  );
  
  // Register custom variant to force theme color
  snackbarService.registerCustomSnackbarConfig(
    variant: 'theme',
    config: SnackbarConfig(
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFF0b436a),
      textColor: Colors.white,
      titleColor: Colors.white,
      messageColor: Colors.white,
      margin: const EdgeInsets.all(16),
      borderRadius: 8,
      duration: const Duration(seconds: 3),
      isDismissible: true,
    ),
  );
  locator.registerLazySingleton(() => snackbarService);
}
