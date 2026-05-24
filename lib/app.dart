import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:nlfbcattendance/modules/main_page/mainPage.dart';
// import 'package:stacked_services/stacked_services.dart';
import 'theme/app_theme.dart';
// import 'app/app.locator.dart';

class NLFBCAttendanceApp extends StatelessWidget {
  const NLFBCAttendanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NLFBC Attendance',
      theme: AppTheme.theme,
      home: Mainpage(),
      // navigatorKey: StackedService.navigatorKey,
      // onGenerateRoute: StackedService.onGenerateRoute,
    );
  }
}
