
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/services/notification_service.dart';
import 'features/medicines/controllers/medicine_controller.dart';
import 'features/medicines/views/main_navigation_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService.instance.init();

  Get.put(MedicineController());

  runApp(const DoseMateApp());
}

class DoseMateApp extends StatelessWidget {
  const DoseMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DoseMate',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7561D8),
          primary: const Color(0xFF7561D8),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F7FC),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF8F7FC),
          foregroundColor: Color(0xFF29243D),
          elevation: 0,
          centerTitle: false,
        ),
      ),
      home: const MainNavigationPage(),
    );
  }
}
