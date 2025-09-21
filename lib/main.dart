import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'storage_service.dart';
import 'home_page.dart'; // new: your Home screen

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();                 // ✅ init Hive/box
  final cameras = await availableCameras();
  runApp(SmartScanApp(cameras: cameras));
}

class SmartScanApp extends StatelessWidget {
  final List<CameraDescription> cameras;
  const SmartScanApp({super.key, required this.cameras});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Scan',
      theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal)),
      home: HomePage(cameras: cameras),        // ✅ start at Home
    );
  }
}
